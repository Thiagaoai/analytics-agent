---
name: anomaly-detector
description: Detecta anomalias em métricas e gera alertas com hipótese e ação.
---

# SKILL: anomaly-detector | Priority: 9

## WHEN TO USE
- Monitoramento contínuo
- Após deploy (verificar se quebrou algo)
- Relatórios semanais/mensais

## MÉTRICAS MONITORADAS
- Tráfego orgânico (queda > 30% = alerta)
- Taxa de conversão (queda > 20% = alerta)
- Bounce rate (aumento > 15% = alerta)
- Page load time (aumento > 1s = alerta)
- Revenue/ROAS (queda > 25% = alerta)

## OUTPUT DO ALERTA
```
🚨 ANOMALIA DETECTADA

Métrica: [nome]
Valor atual: [X]
Valor esperado: [Y] (média 30 dias)
Delta: [Z%]

Hipóteses:
1. [hipótese mais provável]
2. [segunda hipótese]
3. [terceira hipótese]

Ação recomendada:
- [ação imediata]

Próximo passo:
- [o que verificar]
```

## PROHIBITED
- Nunca alertar sem hipótese
- Nunca ignorar sazonalidade (Black Friday, recesso)
- Nunca criar pânico sem dados suficientes (mínimo 7 dias de baseline)
