import 'dart:async';

import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/wallet_models.dart';
import '../utils/resilient_stream.dart';

const bool _kPixSandboxGateway = bool.hasEnvironment('PIX_SANDBOX')
    ? bool.fromEnvironment('PIX_SANDBOX')
    : kDebugMode;

/// Carteira do cliente: saldo, extrato e recarga Pix. Única camada que conhece as
/// tabelas/RPCs financeiras. O servidor é a autoridade (o app nunca escreve saldo).
class WalletService {
  WalletService([SupabaseClient? client]) : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;

  String get _uid {
    final u = _client.auth.currentUser;
    if (u == null) throw const AuthException('Sessão expirada.');
    return u.id;
  }

  /// Saldo atual (garante a carteira e o seed de R$ 1.200,00 no primeiro acesso).
  Future<ClientWallet> wallet() async {
    final r = await _client.rpc('my_client_wallet');
    return ClientWallet.fromMap(Map<String, dynamic>.from(r as Map));
  }

  /// Saldo em TEMPO REAL: primeiro valor imediato (RPC) e depois cada mudança via Realtime.
  ///
  /// O Realtime é envolvido por [resilientStream]: se o canal cair, reconecta
  /// sozinho com backoff exponencial (sem ficar com saldo "congelado").
  Stream<ClientWallet> walletStream() async* {
    yield await wallet();
    yield* resilientStream<ClientWallet>(
      () => _client
          .from('client_wallets')
          .stream(primaryKey: ['client_id'])
          .eq('client_id', _uid)
          .map((rows) => rows.isEmpty ? ClientWallet.empty : ClientWallet.fromMap(rows.first)),
    );
  }

  /// Extrato em tempo real (mais novo primeiro).
  Stream<List<WalletEntry>> statementStream({int limit = 60}) => resilientStream<List<WalletEntry>>(
        () => _client
            .from('wallet_statement')
            .stream(primaryKey: ['id'])
            .eq('client_id', _uid)
            .order('created_at', ascending: false)
            .limit(limit)
            .map((rows) => rows.map(WalletEntry.fromMap).toList()),
      );

  /// Gera a cobrança Pix. A [idempotencyKey] faz o duplo clique devolver o MESMO Pix.
  /// Em produção (`!PIX_SANDBOX`), solicita QR Code dinâmico na Conta Mestre SLU Asaas
  /// (`asaas-pix-bridge`), com fallback resiliente quando o gateway ainda não estiver habilitado.
  Future<PixTopup> createTopup(int amountCents, String idempotencyKey) async {
    final r = await _client.rpc(
      'create_topup',
      params: {'p_amount_cents': amountCents, 'p_idempotency_key': idempotencyKey},
    );
    final baseTopup = PixTopup.fromMap(Map<String, dynamic>.from(r as Map));
    if (_kPixSandboxGateway) return baseTopup;

    try {
      final res = await _client.functions.invoke(
        'asaas-pix-bridge',
        body: <String, dynamic>{
          'action': 'create_pix_charge',
          'topup_id': baseTopup.id,
        },
      );
      final data = res.data;
      if (data is Map && data['topup'] is Map) {
        return PixTopup.fromMap(Map<String, dynamic>.from(data['topup'] as Map));
      }
      if (data is Map && data['brcode'] is String && (data['brcode'] as String).trim().isNotEmpty) {
        return PixTopup(
          id: baseTopup.id,
          amountCents: baseTopup.amountCents,
          txid: baseTopup.txid,
          brcode: (data['brcode'] as String).trim(),
          status: baseTopup.status,
          expiresAt: baseTopup.expiresAt,
        );
      }
    } catch (_) {
      // Fallback resiliente caso `ASAAS_PRODUCTION_API_KEY` ainda não esteja provisionada
    }
    return baseTopup;
  }

  /// Status do Pix em tempo real (a confirmação do banco/webhook chega por aqui).
  Stream<PixTopup> topupStream(String id) => resilientStream<PixTopup>(
        () => _client
            .from('pix_topups')
            .stream(primaryKey: ['id'])
            .eq('id', id)
            .where((rows) => rows.isNotEmpty)
            .map((rows) => PixTopup.fromMap(rows.first)),
      );

  /// "1-Click Bank Approval" (modo de teste): o próprio usuário aprova o Pix.
  Future<void> simulatePayment(String topupId) => _client.rpc('simulate_pix_payment', params: {'p_topup': topupId});
}
