# -*- coding: utf-8 -*-
"""Modelo financeiro do Ano 1 (reproduz fluxo_de_caixa_12m.csv) + cenários de sensibilidade."""

OS = [15, 25, 40, 55, 75, 95, 120, 150, 180, 210, 230, 250]
TICKET = 180.0
TAKE = [0.12] * 6 + [0.14] * 6        # take efetivo sobre o GMV (premissa da planilha)
GATEWAY = 0.015                          # 1,5% do GMV
DAS = 0.06                               # 6% sobre a receita bruta da plataforma
FIXED = [1290, 600, 600, 800, 800, 800, 3150, 3150, 3450, 3650, 3950, 3950]
SEED = 2500.0


def model(os_factor=1.0, take_override=None, ticket=TICKET, fixed_factor=1.0):
    rows = []
    bal = SEED
    for i in range(12):
        n = OS[i] * os_factor
        gmv = n * ticket
        take = take_override if take_override is not None else TAKE[i]
        rev = gmv * take
        ded = gmv * GATEWAY + rev * DAS
        mc = rev - ded
        fx = FIXED[i] * fixed_factor
        net = mc - fx
        bal += net
        rows.append(dict(m=i + 1, os=n, gmv=gmv, rev=rev, ded=ded, mc=mc, fixed=fx, net=net, bal=bal))
    return rows


def summary(rows):
    be = next((r["m"] for r in rows if r["net"] > 0), None)
    payback = next((r["m"] for r in rows if r["bal"] >= SEED + 0 and False), None)
    minbal = min(r["bal"] for r in rows)
    minm = [r["m"] for r in rows if r["bal"] == minbal][0]
    return dict(os=sum(r["os"] for r in rows), gmv=sum(r["gmv"] for r in rows), rev=sum(r["rev"] for r in rows),
                net=sum(r["net"] for r in rows), final=rows[-1]["bal"], minbal=minbal, minm=minm,
                positive_months=sum(1 for r in rows if r["net"] > 0))


if __name__ == "__main__":
    base = model()
    for r in base:
        print(r["m"], round(r["os"]), round(r["gmv"], 2), round(r["rev"], 2), round(-r["ded"], 2), round(r["mc"], 2),
              round(-r["fixed"], 2), round(r["net"], 2), round(r["bal"], 2))
    print(summary(base))
    for name, kw in [("volume -30%", dict(os_factor=0.7)), ("volume +30%", dict(os_factor=1.3)),
                     ("take 9% do GMV", dict(take_override=0.09)), ("take 10%", dict(take_override=0.10)),
                     ("volume -30% e take 9%", dict(os_factor=0.7, take_override=0.09)),
                     ("ticket 120", dict(ticket=120.0)), ("custos fixos +25%", dict(fixed_factor=1.25))]:
        s = summary(model(**kw))
        print(name, {k: round(v, 2) for k, v in s.items()})
