import 'dart:async';
import 'dart:convert';

import 'package:desperrengue_app/core/models/account_models.dart';
import 'package:desperrengue_app/core/models/user_profile.dart';
import 'package:desperrengue_app/core/services/app_session.dart';
import 'package:desperrengue_app/core/services/profile_service.dart';
import 'package:desperrengue_app/core/services/provider_service.dart';
import 'package:desperrengue_app/core/services/registration_guard_service.dart';
import 'package:desperrengue_app/core/services/welcome_cinema_tracker.dart';
import 'package:desperrengue_app/core/ui/app_theme.dart';
import 'package:desperrengue_app/features/auth/presentation/cadastro_dados_basicos.dart';
import 'package:desperrengue_app/features/auth/presentation/cadastro_verificacao_otp.dart';
import 'package:desperrengue_app/features/auth/presentation/desperrengue_welcome_cinema_screen.dart';
import 'package:desperrengue_app/features/auth/presentation/existing_account_sheets.dart';
import 'package:desperrengue_app/features/auth/presentation/login_screen.dart';
import 'package:desperrengue_app/features/auth/presentation/password_recovery_screen.dart';
import 'package:desperrengue_app/features/auth/presentation/post_auth_router.dart';
import 'package:desperrengue_app/features/auth/presentation/role_selection_screen.dart';
import 'package:desperrengue_app/features/founder/data/founder_cockpit_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const String _kCeoEmail = 'wagneroliveira2395@gmail.com';
const String _kSharedUid = '86c017d2-a157-43be-96f1-8e88bdf1a475';

typedef _MockHttpHandler = Future<http.Response> Function(_CapturedHttpRequest req);

class _CapturedHttpRequest {
  const _CapturedHttpRequest({
    required this.method,
    required this.url,
    required this.headers,
    required this.bodyBytes,
  });

  final String method;
  final Uri url;
  final Map<String, String> headers;
  final List<int> bodyBytes;

  String get body => utf8.decode(bodyBytes);
}

class _FakeHttpClient extends http.BaseClient {
  _FakeHttpClient(this._handler);

  final _MockHttpHandler _handler;
  final List<_CapturedHttpRequest> requests = <_CapturedHttpRequest>[];

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final bytes = await request.finalize().toBytes();
    final captured = _CapturedHttpRequest(
      method: request.method,
      url: request.url,
      headers: Map<String, String>.from(request.headers),
      bodyBytes: bytes,
    );
    requests.add(captured);

    final response = await _handler(captured);
    return http.StreamedResponse(
      Stream<List<int>>.value(response.bodyBytes),
      response.statusCode,
      headers: response.headers,
      reasonPhrase: response.reasonPhrase,
      request: request,
    );
  }
}

class _FakeProfileService extends ProfileService {
  _FakeProfileService(this._onFetch);

  final Future<UserProfile?> Function() _onFetch;
  int signOutCalls = 0;

  @override
  Future<UserProfile?> fetchCurrent() => _onFetch();

  @override
  Future<UserProfile?> cachedProfile() async => null;

  @override
  Future<void> signOut() async {
    signOutCalls++;
    AppSession.instance.reset();
  }
}

String _buildValidJwt({
  String sub = _kSharedUid,
  String email = _kCeoEmail,
  String sessionTag = 'mkt',
}) {
  String b64UrlJson(Map<String, dynamic> data) =>
      base64Url.encode(utf8.encode(jsonEncode(data))).replaceAll('=', '');

  final header = b64UrlJson(<String, dynamic>{'alg': 'HS256', 'typ': 'JWT'});
  final payload = b64UrlJson(<String, dynamic>{
    'sub': sub,
    'email': email,
    'aud': 'authenticated',
    'role': 'authenticated',
    'session_tag': sessionTag,
    'iat': 1764870000,
    'exp': 4102444800, // 2100-01-01 UTC
  });
  final sig = base64Url
      .encode(utf8.encode('sig-$sessionTag'))
      .replaceAll('=', '');
  return '$header.$payload.$sig';
}

Map<String, dynamic> _buildGoTrueUserJson({
  String id = _kSharedUid,
  String email = _kCeoEmail,
  Map<String, dynamic> userMetadata = const <String, dynamic>{
    'full_name': 'Wagner Oliveira',
    'marketplace_registered': true,
  },
  String createdAt = '2026-06-15T12:00:00.000Z',
}) {
  return <String, dynamic>{
    'id': id,
    'aud': 'authenticated',
    'role': 'authenticated',
    'email': email,
    'email_confirmed_at': '2026-06-15T12:00:00.000Z',
    'app_metadata': <String, dynamic>{'provider': 'email', 'providers': <String>['email']},
    'user_metadata': userMetadata,
    'identities': <Map<String, dynamic>>[
      <String, dynamic>{
        'id': 'id-email-1',
        'user_id': id,
        'identity_id': '22222222-3333-4444-8555-666666666666',
        'identity_data': <String, dynamic>{'sub': id, 'email': email},
        'provider': 'email',
        'created_at': createdAt,
        'last_sign_in_at': createdAt,
      },
    ],
    'created_at': createdAt,
    'updated_at': createdAt,
  };
}

Widget _wrapPublicApp(Widget home, {bool disableAnimations = false}) {
  return ProviderScope(
    key: UniqueKey(),
    child: MaterialApp(
      key: UniqueKey(),
      theme: AppTheme.resolve(UserMode.client, Brightness.light),
      builder: (context, child) {
        final mq = MediaQuery.of(context);
        return MediaQuery(
          data: mq.copyWith(disableAnimations: disableAnimations),
          child: child!,
        );
      },
      home: home,
    ),
  );
}

void _assertZeroCeoLeakInPublicTree(WidgetTester tester) {
  const forbiddenTokens = <String>[
    'Desperrengue CEO',
    'Cofre Soberano',
    'Sala de Guerra',
    'Senha Mestra',
    'Monocrático',
    'ERR_MONOCRATIC',
    'INTRUSION_CANARY',
  ];

  final wordCeoRe = RegExp(r'\bCEO\b', caseSensitive: false);

  for (final element in find.byType(Text).evaluate()) {
    final w = element.widget as Text;
    final text = (w.data ?? w.textSpan?.toPlainText() ?? '').trim();
    if (text.isEmpty) continue;
    expect(
      wordCeoRe.hasMatch(text),
      isFalse,
      reason: 'Vazamento proibido de "CEO" detectado na UI pública: "$text"',
    );
    for (final token in forbiddenTokens) {
      expect(
        text.toLowerCase().contains(token.toLowerCase()),
        isFalse,
        reason: 'Vazamento soberano "$token" detectado na UI pública: "$text"',
      );
    }
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    WelcomeCinemaTracker.resetMemoryStateForTesting();
    AppSession.instance.reset();
  });

  group('1. Cadastro em estado sombra (CEO_SHADOW_ONLY) -> OTP -> Cinema -> Seleção de Perfil', () {
    testWidgets(
      'wagneroliveira2395@gmail.com cria conta comum, confirma OTP 6d (com backoff 20s) e chega ao Cinema de Boas-Vindas -> RoleSelectionScreen sem mencionar CEO',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(390, 844));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        String? capturedShadowEmail;
        String? capturedShadowName;
        String? capturedShadowPassword;
        String? capturedOtpChallengeId;
        String? capturedVerifiedCode;
        int resendCount = 0;

        final provisionedProfile = UserProfile.fromMap(<String, dynamic>{
          'id': _kSharedUid,
          'full_name': 'Wagner Oliveira',
          'is_client': false,
          'is_provider': false,
          'client_setup_done': false,
          'provider_setup_done': false,
          'verification_status': 'NOT_SUBMITTED',
        });

        final fakeProfiles = _FakeProfileService(() async => provisionedProfile);
        final authUser = User.fromJson(_buildGoTrueUserJson())!;

        await tester.pumpWidget(
          _wrapPublicApp(
            CadastroDadosBasicosScreen(
              customPrecheckEmail: (email) async {
                expect(email, _kCeoEmail);
                return SignupEmailEligibility.available;
              },
              customSignUp: ({
                required email,
                required password,
                required fullName,
              }) async {
                // Emula exatamente o retorno silencioso/ofuscado do GoTrue quando
                // auth.users já possui wagneroliveira2395@gmail.com em CEO_SHADOW_ONLY.
                return AuthResponse(
                  user: User(
                    id: _kSharedUid,
                    appMetadata: const <String, dynamic>{},
                    userMetadata: const <String, dynamic>{},
                    aud: 'authenticated',
                    email: email,
                    createdAt: '2026-06-15T12:00:00.000Z',
                    identities: const <UserIdentity>[],
                  ),
                  session: null,
                );
              },
              customInitiateShadowSignup: ({
                required email,
                required fullName,
                required password,
              }) async {
                capturedShadowEmail = email;
                capturedShadowName = fullName;
                capturedShadowPassword = password;
                return const ShadowSignupInitiationResult(
                  initiated: true,
                  challengeId: '99999999-aaaa-4bbb-8ccc-dddddddddddd',
                );
              },
              customResendShadowSignupOtp: ({
                required email,
                challengeId,
              }) async {
                resendCount++;
                return '99999999-aaaa-4bbb-8ccc-eeeeeeeeeeee';
              },
              customVerifyShadowSignupOtp: ({
                required email,
                required code,
                challengeId,
              }) async {
                capturedOtpChallengeId = challengeId;
                capturedVerifiedCode = code;
                return _kSharedUid;
              },
              customOtpPostVerifyDestinationBuilder: (_) => PostAuthRouter(
                profileService: fakeProfiles,
                authUserOverride: authUser,
              ),
            ),
          ),
        );

        _assertZeroCeoLeakInPublicTree(tester);

        final fields = find.byType(TextFormField);
        expect(fields, findsNWidgets(4));
        await tester.enterText(fields.at(0), 'Wagner Oliveira');
        await tester.enterText(fields.at(1), _kCeoEmail);
        await tester.enterText(fields.at(2), 'MktWagner@2026');
        await tester.enterText(fields.at(3), 'MktWagner@2026');
        await tester.pump();

        final checkbox = find.byType(Checkbox);
        await tester.ensureVisible(checkbox);
        await tester.tap(checkbox);
        await tester.pump();

        final submitBtn = find.widgetWithText(ElevatedButton, 'Cadastrar');
        await tester.ensureVisible(submitBtn);
        await tester.tap(submitBtn);
        await tester.pumpAndSettle();

        expect(capturedShadowEmail, _kCeoEmail);
        expect(capturedShadowName, 'Wagner Oliveira');
        expect(capturedShadowPassword, 'MktWagner@2026');
        expect(find.byType(ExistingAccountDetectedSheet), findsNothing);
        expect(find.byType(CadastroVerificacaoOtpScreen), findsOneWidget);
        expect(find.textContaining(_kCeoEmail), findsOneWidget);
        _assertZeroCeoLeakInPublicTree(tester);

        // Valida reenvio e cronômetro de backoff (1ª tentativa = 20 segundos)
        final resendBtn = find.textContaining('Reenviar');
        await tester.ensureVisible(resendBtn);
        await tester.tap(resendBtn);
        await tester.pump();
        expect(resendCount, 1);
        expect(find.textContaining('20 segundos'), findsOneWidget);

        // Preenche os 6 dígitos do OTP e confirma
        await tester.enterText(find.byType(TextField), '829401');
        await tester.pump();

        final confirmBtn = find.text('Confirmar Código');
        await tester.ensureVisible(confirmBtn);
        await tester.tap(confirmBtn);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 600));

        expect(capturedOtpChallengeId, '99999999-aaaa-4bbb-8ccc-eeeeeeeeeeee');
        expect(capturedVerifiedCode, '829401');

        // Deve estar exibindo o Cinema de Boas-Vindas pós-cadastro!
        expect(find.byType(DesperrengueWelcomeCinemaScreen), findsOneWidget);
        _assertZeroCeoLeakInPublicTree(tester);

        // Conclui o Cinema -> avança para RoleSelectionScreen
        final cinemaWidget = tester.widget<DesperrengueWelcomeCinemaScreen>(
          find.byType(DesperrengueWelcomeCinemaScreen),
        );
        cinemaWidget.onCompleted();
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 600));

        expect(find.byType(RoleSelectionScreen), findsOneWidget);
        _assertZeroCeoLeakInPublicTree(tester);
      },
    );

    test(
      'RegistrationGuardService executa initiateShadowSignup, bloqueio de 5 tentativas e verifyShadowSignupOtp hidratando setSession via HTTP real',
      () async {
        final accessJwt = _buildValidJwt(sessionTag: 'shadow_verified');
        int verifyCalls = 0;

        final fakeHttp = _FakeHttpClient((req) async {
          if (req.url.path.endsWith('/functions/v1/signup-eligibility-guard')) {
            final body = jsonDecode(req.body) as Map<String, dynamic>;
            final action = body['action'];
            if (action == 'initiate_shadow_signup') {
              return http.Response(
                jsonEncode(<String, dynamic>{
                  'ok': true,
                  'status': 'CHALLENGE_SENT',
                  'challenge_id': 'aaaaaaaa-bbbb-4ccc-8ddd-eeeeeeeeeeee',
                }),
                200,
                headers: const <String, String>{'content-type': 'application/json'},
              );
            }
            if (action == 'verify_shadow_signup_otp') {
              verifyCalls++;
              if (verifyCalls == 1) {
                return http.Response(
                  jsonEncode(<String, dynamic>{
                    'ok': false,
                    'error_code': 'ERR_SHADOW_OTP_MAX_ATTEMPTS',
                    'remaining_attempts': 0,
                  }),
                  200,
                  headers: const <String, String>{'content-type': 'application/json'},
                );
              }
              return http.Response(
                jsonEncode(<String, dynamic>{
                  'ok': true,
                  'status': 'VERIFIED',
                  'user_id': _kSharedUid,
                  'access_token': accessJwt,
                  'refresh_token': 'refresh-mkt-token-123',
                  'expires_in': 3600,
                }),
                200,
                headers: const <String, String>{'content-type': 'application/json'},
              );
            }
          }

          if (req.url.path.endsWith('/auth/v1/user')) {
            return http.Response(
              jsonEncode(_buildGoTrueUserJson()),
              200,
              headers: const <String, String>{'content-type': 'application/json'},
            );
          }

          return http.Response('{}', 200);
        });

        final client = SupabaseClient(
          'http://localhost:54321',
          'anon-test-key',
          httpClient: fakeHttp,
          authOptions: const AuthClientOptions(autoRefreshToken: false),
        );
        final guard = RegistrationGuardService(client);

        final initRes = await guard.initiateShadowSignup(
          email: _kCeoEmail,
          fullName: 'Wagner Oliveira',
          password: 'MktWagner@2026',
        );
        expect(initRes.initiated, isTrue);
        expect(initRes.challengeId, 'aaaaaaaa-bbbb-4ccc-8ddd-eeeeeeeeeeee');

        await expectLater(
          () => guard.verifyShadowSignupOtp(
            email: _kCeoEmail,
            code: '000000',
            challengeId: initRes.challengeId,
          ),
          throwsA(
            isA<AuthException>().having(
              (e) => e.message,
              'message',
              contains('Limite de 5 tentativas'),
            ),
          ),
        );

        final verifiedUid = await guard.verifyShadowSignupOtp(
          email: _kCeoEmail,
          code: '829401',
          challengeId: initRes.challengeId,
        );
        expect(verifiedUid, _kSharedUid);
        expect(client.auth.currentUser?.email, _kCeoEmail);
        expect(client.auth.currentSession?.accessToken, accessJwt);
      },
    );
  });

  group('2. Conta já ativa no Marketplace (MARKETPLACE_REGISTERED) exibe ExistingAccountDetectedSheet', () {
    testWidgets(
      'wagneroliveira2395@gmail.com já cadastrado vê ExistingAccountDetectedSheet com ações de Login e Recuperar Senha',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(390, 844));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        bool signUpCalled = false;

        await tester.pumpWidget(
          _wrapPublicApp(
            CadastroDadosBasicosScreen(
              customPrecheckEmail: (email) async {
                expect(email, _kCeoEmail);
                return SignupEmailEligibility.alreadyRegisteredConfirmed;
              },
              customSignUp: ({
                required email,
                required password,
                required fullName,
              }) async {
                signUpCalled = true;
                throw UnimplementedError();
              },
            ),
            disableAnimations: true,
          ),
        );

        final fields = find.byType(TextFormField);
        await tester.enterText(fields.at(0), 'Wagner Oliveira');
        await tester.enterText(fields.at(1), _kCeoEmail);
        await tester.enterText(fields.at(2), 'MktWagner@2026');
        await tester.enterText(fields.at(3), 'MktWagner@2026');
        await tester.pump();

        final checkbox = find.byType(Checkbox);
        await tester.ensureVisible(checkbox);
        await tester.tap(checkbox);
        await tester.pump();

        final submitBtn = find.widgetWithText(ElevatedButton, 'Cadastrar');
        await tester.ensureVisible(submitBtn);
        await tester.tap(submitBtn);
        await tester.pumpAndSettle();

        expect(signUpCalled, isFalse);
        expect(find.byType(ExistingAccountDetectedSheet), findsOneWidget);
        _assertZeroCeoLeakInPublicTree(tester);

        // Valida ação de recuperação de senha pública
        final recoverBtn = find.byKey(
          const Key('btn-existing-account-recover-password'),
        );
        expect(recoverBtn, findsOneWidget);
        await tester.ensureVisible(recoverBtn);
        await tester.pumpAndSettle();
        await tester.tap(recoverBtn);
        await tester.pumpAndSettle();

        expect(find.byType(PasswordRecoveryScreen), findsOneWidget);
        _assertZeroCeoLeakInPublicTree(tester);
      },
    );

    testWidgets(
      'ação principal de ExistingAccountDetectedSheet leva para LoginScreen com wagneroliveira2395@gmail.com pré-preenchido',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(390, 844));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        await tester.pumpWidget(
          _wrapPublicApp(
            CadastroDadosBasicosScreen(
              customPrecheckEmail: (_) async =>
                  SignupEmailEligibility.alreadyRegisteredConfirmed,
            ),
            disableAnimations: true,
          ),
        );

        final fields = find.byType(TextFormField);
        await tester.enterText(fields.at(0), 'Wagner Oliveira');
        await tester.enterText(fields.at(1), _kCeoEmail);
        await tester.enterText(fields.at(2), 'MktWagner@2026');
        await tester.enterText(fields.at(3), 'MktWagner@2026');
        await tester.pump();

        final checkbox = find.byType(Checkbox);
        await tester.ensureVisible(checkbox);
        await tester.tap(checkbox);
        await tester.pump();

        final submitBtn = find.widgetWithText(ElevatedButton, 'Cadastrar');
        await tester.ensureVisible(submitBtn);
        await tester.tap(submitBtn);
        await tester.pumpAndSettle();

        final loginBtn = find.byKey(
          const Key('btn-existing-account-go-login'),
        );
        expect(loginBtn, findsOneWidget);
        await tester.ensureVisible(loginBtn);
        await tester.pumpAndSettle();
        await tester.tap(loginBtn);
        await tester.pumpAndSettle();

        expect(find.byType(LoginScreen), findsOneWidget);
        expect(find.text(_kCeoEmail), findsWidgets);
        _assertZeroCeoLeakInPublicTree(tester);
      },
    );
  });

  group('3. Auto-provisionamento determinístico pós-OAuth / pós-reset (ensure_marketplace_profile)', () {
    testWidgets(
      'ProfileService.fetchCurrent() + PostAuthRouter criam perfil limpo via ensure_marketplace_profile quando public.profiles retorna vazio após OAuth',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(390, 844));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        int profilesSelectCount = 0;
        Map<String, dynamic>? ensureRpcParams;

        final provisionedRow = <String, dynamic>{
          'id': _kSharedUid,
          'full_name': 'Wagner Oliveira',
          'role': null,
          'is_client': false,
          'is_provider': false,
          'client_setup_done': false,
          'provider_setup_done': false,
          'verification_status': 'NOT_SUBMITTED',
          'marketplace_registered': true,
        };

        final fakeHttp = _FakeHttpClient((req) async {
          if (req.url.path.endsWith('/auth/v1/user')) {
            return http.Response(
              jsonEncode(
                _buildGoTrueUserJson(
                  // Simula metadado legado com sufixo "(CEO)" e conta antiga de meses atrás
                  userMetadata: const <String, dynamic>{
                    'display_name': 'Wagner Oliveira (CEO)',
                    'sovereign_ceo_only': true,
                  },
                  createdAt: '2026-01-10T08:00:00.000Z',
                ),
              ),
              200,
              headers: const <String, String>{'content-type': 'application/json'},
            );
          }

          if (req.url.path.endsWith('/rest/v1/profiles')) {
            profilesSelectCount++;
            // 1ª consulta retorna null/vazio (sem linha em public.profiles);
            // 2ª consulta (após ensure_marketplace_profile) retorna a linha criada!
            if (profilesSelectCount == 1) {
              return http.Response(
                'null',
                200,
                headers: const <String, String>{
                  'content-type': 'application/vnd.pgrst.object+json',
                },
              );
            }
            return http.Response(
              jsonEncode(provisionedRow),
              200,
              headers: const <String, String>{
                'content-type': 'application/vnd.pgrst.object+json',
              },
            );
          }

          if (req.url.path.endsWith('/rest/v1/rpc/ensure_marketplace_profile')) {
            ensureRpcParams = jsonDecode(req.body) as Map<String, dynamic>;
            return http.Response(
              jsonEncode(provisionedRow),
              200,
              headers: const <String, String>{'content-type': 'application/json'},
            );
          }

          return http.Response('{}', 200);
        });

        final oauthClient = SupabaseClient(
          'http://localhost:54321',
          'anon-test-key',
          httpClient: fakeHttp,
          authOptions: const AuthClientOptions(autoRefreshToken: false),
        );
        await oauthClient.auth.setSession(
          'oauth-refresh-token',
          accessToken: _buildValidJwt(sessionTag: 'oauth_google'),
        );

        final profileService = ProfileService(oauthClient);

        await tester.pumpWidget(
          _wrapPublicApp(
            PostAuthRouter(
              profileService: profileService,
              authUserOverride: oauthClient.auth.currentUser,
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));

        // Provou: removeu "(CEO)" antes de enviar à RPC e recarregou perfil sem travar na tela de erro!
        expect(ensureRpcParams, isNotNull);
        expect(ensureRpcParams!['p_preferred_full_name'], 'Wagner Oliveira');
        expect(profilesSelectCount, 2);
        expect(
          find.textContaining('Não foi possível carregar o seu perfil'),
          findsNothing,
        );
        expect(find.byType(DesperrengueWelcomeCinemaScreen), findsOneWidget);
        _assertZeroCeoLeakInPublicTree(tester);

        // Conclui o Cinema -> exibe RoleSelectionScreen
        final cinema = tester.widget<DesperrengueWelcomeCinemaScreen>(
          find.byType(DesperrengueWelcomeCinemaScreen),
        );
        cinema.onCompleted();
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));

        expect(find.byType(RoleSelectionScreen), findsOneWidget);
        _assertZeroCeoLeakInPublicTree(tester);
      },
    );
  });

  group('4. Isolamento estrito de Logout entre Desperrengue e Desperrengue CEO (SignOutScope.local)', () {
    test(
      'ProfileService.signOut() e FounderCockpitRepository.signOut() disparam scope=local e jamais derrubam a sessão paralela do outro app',
      () async {
        final List<Uri> mktLogoutUrls = <Uri>[];
        final List<Uri> ceoLogoutUrls = <Uri>[];

        final mktHttp = _FakeHttpClient((req) async {
          if (req.url.path.endsWith('/auth/v1/user')) {
            return http.Response(
              jsonEncode(_buildGoTrueUserJson()),
              200,
              headers: const <String, String>{'content-type': 'application/json'},
            );
          }
          if (req.url.path.endsWith('/auth/v1/logout')) {
            mktLogoutUrls.add(req.url);
            return http.Response('', 204);
          }
          return http.Response('{}', 200);
        });

        final ceoHttp = _FakeHttpClient((req) async {
          if (req.url.path.endsWith('/auth/v1/user')) {
            return http.Response(
              jsonEncode(_buildGoTrueUserJson()),
              200,
              headers: const <String, String>{'content-type': 'application/json'},
            );
          }
          if (req.url.path.endsWith('/auth/v1/logout')) {
            ceoLogoutUrls.add(req.url);
            return http.Response('', 204);
          }
          if (req.url.path.endsWith('/rest/v1/rpc/ceo_lock_sovereign_vault')) {
            return http.Response('{"ok":true}', 200);
          }
          return http.Response('{}', 200);
        });

        final mktClient = SupabaseClient(
          'http://localhost:54321',
          'anon-test-key',
          httpClient: mktHttp,
          authOptions: const AuthClientOptions(autoRefreshToken: false),
        );
        final ceoClient = SupabaseClient(
          'http://localhost:54321',
          'anon-test-key',
          httpClient: ceoHttp,
          authOptions: const AuthClientOptions(autoRefreshToken: false),
        );

        await mktClient.auth.setSession(
          'mkt-refresh-1',
          accessToken: _buildValidJwt(sessionTag: 'mkt_app'),
        );
        await ceoClient.auth.setSession(
          'ceo-refresh-1',
          accessToken: _buildValidJwt(sessionTag: 'ceo_app'),
        );

        expect(mktClient.auth.currentUser?.email, _kCeoEmail);
        expect(ceoClient.auth.currentUser?.email, _kCeoEmail);

        // 1) Sair do Desperrengue (Cliente/Profissional) -> scope=local, CEO segue logado!
        final profileService = ProfileService(mktClient);
        await profileService.signOut();

        expect(mktLogoutUrls, hasLength(1));
        expect(mktLogoutUrls.single.queryParameters['scope'], 'local');
        expect(mktClient.auth.currentSession, isNull);
        expect(
          ceoClient.auth.currentSession,
          isNotNull,
          reason: 'Logout no app público jamais pode encerrar a sessão do Desperrengue CEO',
        );
        expect(ceoClient.auth.currentUser?.email, _kCeoEmail);

        // Re-hidrata sessão do app público para testar direção inversa (CEO -> Público)
        await mktClient.auth.setSession(
          'mkt-refresh-2',
          accessToken: _buildValidJwt(sessionTag: 'mkt_app_2'),
        );
        expect(mktClient.auth.currentSession, isNotNull);

        // 2) Sair do Desperrengue CEO -> scope=local, app público segue logado!
        final ceoRepo = FounderCockpitRepository(
          gateway: SupabaseCeoBackendGateway(client: ceoClient),
        );
        await ceoRepo.signOut();

        expect(ceoLogoutUrls, hasLength(1));
        expect(ceoLogoutUrls.single.queryParameters['scope'], 'local');
        expect(ceoClient.auth.currentSession, isNull);
        expect(
          mktClient.auth.currentSession,
          isNotNull,
          reason: 'Logout no Desperrengue CEO jamais pode encerrar a sessão do app público',
        );
        expect(mktClient.auth.currentUser?.email, _kCeoEmail);
      },
    );
  });

  group('5. Verificação Pendente Sombra & Supressão Anti-Ressurreição no Offboarding LGPD', () {
    testWidgets(
      'PendingVerificationDetectedSheet em CEO_SHADOW_ONLY reemite desafio sombra e conclui OTP 6d -> Cinema -> RoleSelectionScreen',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(390, 844));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        bool legacyGoTrueResendCalled = false;
        String? capturedChallengeId;
        String? capturedCode;

        final provisionedProfile = UserProfile.fromMap(<String, dynamic>{
          'id': _kSharedUid,
          'full_name': 'Wagner Oliveira',
          'is_client': false,
          'is_provider': false,
          'client_setup_done': false,
          'provider_setup_done': false,
          'verification_status': 'NOT_SUBMITTED',
        });
        final fakeProfiles = _FakeProfileService(() async => provisionedProfile);
        final authUser = User.fromJson(_buildGoTrueUserJson())!;

        await tester.pumpWidget(
          _wrapPublicApp(
            CadastroDadosBasicosScreen(
              customPrecheckEmail: (email) async {
                expect(email, _kCeoEmail);
                return SignupEmailEligibility.pendingEmailVerification;
              },
              customResendSignupOtp: (_) async {
                legacyGoTrueResendCalled = true;
              },
              customInitiateShadowSignup: ({
                required email,
                required fullName,
                required password,
              }) async {
                expect(email, _kCeoEmail);
                expect(fullName, 'Wagner Oliveira');
                expect(password, 'MktWagner@2026');
                return const ShadowSignupInitiationResult(
                  initiated: true,
                  challengeId: '77777777-aaaa-4bbb-8ccc-dddddddddddd',
                );
              },
              customVerifyShadowSignupOtp: ({
                required email,
                required code,
                challengeId,
              }) async {
                capturedChallengeId = challengeId;
                capturedCode = code;
                return _kSharedUid;
              },
              customOtpPostVerifyDestinationBuilder: (_) => PostAuthRouter(
                profileService: fakeProfiles,
                authUserOverride: authUser,
              ),
            ),
            disableAnimations: true,
          ),
        );

        final fields = find.byType(TextFormField);
        await tester.enterText(fields.at(0), 'Wagner Oliveira');
        await tester.enterText(fields.at(1), _kCeoEmail);
        await tester.enterText(fields.at(2), 'MktWagner@2026');
        await tester.enterText(fields.at(3), 'MktWagner@2026');
        await tester.pump();

        final checkbox = find.byType(Checkbox);
        await tester.ensureVisible(checkbox);
        await tester.tap(checkbox);
        await tester.pump();

        final submitBtn = find.widgetWithText(ElevatedButton, 'Cadastrar');
        await tester.ensureVisible(submitBtn);
        await tester.tap(submitBtn);
        await tester.pumpAndSettle();

        expect(find.byType(PendingVerificationDetectedSheet), findsOneWidget);
        _assertZeroCeoLeakInPublicTree(tester);

        final resendAndVerifyBtn = find.byKey(
          const Key('btn-pending-resend-and-verify'),
        );
        expect(resendAndVerifyBtn, findsOneWidget);
        await tester.ensureVisible(resendAndVerifyBtn);
        await tester.tap(resendAndVerifyBtn);
        await tester.pumpAndSettle();

        expect(legacyGoTrueResendCalled, isFalse);
        expect(find.byType(CadastroVerificacaoOtpScreen), findsOneWidget);
        _assertZeroCeoLeakInPublicTree(tester);

        await tester.enterText(find.byType(TextField), '491028');
        await tester.pump();
        await tester.tap(find.text('Confirmar Código'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 600));

        expect(capturedChallengeId, '77777777-aaaa-4bbb-8ccc-dddddddddddd');
        expect(capturedCode, '491028');
        expect(find.byType(DesperrengueWelcomeCinemaScreen), findsOneWidget);
        _assertZeroCeoLeakInPublicTree(tester);
      },
    );

    test(
      'ProviderService.deleteAccount(all) bloqueia auto-provisionamento concorrente antes de signOut()',
      () async {
        int ensureRpcCalls = 0;

        final fakeHttp = _FakeHttpClient((req) async {
          if (req.url.path.endsWith('/auth/v1/user')) {
            return http.Response(
              jsonEncode(_buildGoTrueUserJson()),
              200,
              headers: const <String, String>{'content-type': 'application/json'},
            );
          }
          if (req.url.path.endsWith('/functions/v1/excluir-conta')) {
            return http.Response(
              jsonEncode(<String, dynamic>{
                'deleted': true,
                'scope': 'all',
                'account_removed': true,
                'jobs_deleted': 0,
                'jobs_retained': 1,
              }),
              200,
              headers: const <String, String>{'content-type': 'application/json'},
            );
          }
          if (req.url.path.endsWith('/rest/v1/profiles')) {
            return http.Response(
              'null',
              200,
              headers: const <String, String>{
                'content-type': 'application/vnd.pgrst.object+json',
              },
            );
          }
          if (req.url.path.endsWith('/rest/v1/rpc/ensure_marketplace_profile')) {
            ensureRpcCalls++;
            return http.Response('{}', 200);
          }
          if (req.url.path.endsWith('/auth/v1/logout')) {
            return http.Response('', 204);
          }
          return http.Response('{}', 200);
        });

        final client = SupabaseClient(
          'http://localhost:54321',
          'anon-test-key',
          httpClient: fakeHttp,
          authOptions: const AuthClientOptions(autoRefreshToken: false),
        );
        await client.auth.setSession(
          'mkt-del-refresh',
          accessToken: _buildValidJwt(sessionTag: 'mkt_del'),
        );

        final providerService = ProviderService(client);
        final profileService = ProfileService(client);

        final delResult = await providerService.deleteAccount(
          scope: DeletionScope.all,
        );
        expect(delResult.accountRemoved, isTrue);

        // Qualquer fetchCurrent concorrente antes de signOut NÃO pode chamar ensure_marketplace_profile!
        final fetchedDuringOffboarding = await profileService.fetchCurrent();
        expect(fetchedDuringOffboarding, isNull);
        expect(ensureRpcCalls, 0);

        await profileService.signOut();
        expect(client.auth.currentSession, isNull);
      },
    );

    testWidgets(
      'Falha transitória 502/timeout em initiateShadowSignup exibe erro de conexão e jamais abre falsamente ExistingAccountDetectedSheet',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(390, 844));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        await tester.pumpWidget(
          _wrapPublicApp(
            CadastroDadosBasicosScreen(
              customPrecheckEmail: (_) async => SignupEmailEligibility.available,
              customSignUp: ({
                required email,
                required password,
                required fullName,
              }) async => AuthResponse(
                user: User(
                  id: _kSharedUid,
                  appMetadata: const <String, dynamic>{},
                  userMetadata: const <String, dynamic>{},
                  aud: 'authenticated',
                  createdAt: '2026-06-15T12:00:00.000Z',
                  email: email,
                  identities: const <UserIdentity>[],
                ),
                session: null,
              ),
              customInitiateShadowSignup: ({
                required email,
                required fullName,
                required password,
              }) async => const ShadowSignupInitiationResult(
                initiated: false,
                transientFailure: true,
                errorCode: 'ERR_EMAIL_DELIVERY_FAILED',
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final fields = find.byType(TextFormField);
        await tester.enterText(fields.at(0), 'Wagner Oliveira');
        await tester.enterText(fields.at(1), _kCeoEmail);
        await tester.enterText(fields.at(2), 'MktWagner@2026');
        await tester.enterText(fields.at(3), 'MktWagner@2026');
        await tester.pump();

        final checkbox = find.byType(Checkbox);
        await tester.ensureVisible(checkbox);
        await tester.tap(checkbox);
        await tester.pump();

        final submitBtn = find.widgetWithText(ElevatedButton, 'Cadastrar');
        await tester.ensureVisible(submitBtn);
        await tester.tap(submitBtn);
        await tester.pumpAndSettle();

        expect(find.byType(ExistingAccountDetectedSheet), findsNothing);
        expect(
          find.textContaining('oscilação na conexão'),
          findsOneWidget,
        );
        _assertZeroCeoLeakInPublicTree(tester);
      },
    );
  });
}
