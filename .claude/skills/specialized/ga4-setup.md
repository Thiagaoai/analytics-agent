---
name: ga4-setup
description: Configura Google Analytics 4 com eventos, conversões e audiences.
---

# SKILL: ga4-setup | Priority: 9

## WHEN TO USE
- Novo site ou redesign
- Migração de Universal Analytics para GA4
- Setup de e-commerce tracking

## CHECKLIST
- [ ] GA4 property criada
- [ ] Data streams configurados (web, iOS, Android se houver)
- [ ] Enhanced measurement ativada
- [ ] Custom events definidos (lead, purchase, sign_up, etc.)
- [ ] Conversions marcadas
- [ ] Audiences criadas (engaged users, purchasers, cart abandoners)
- [ ] Google Ads linking (se houver)
- [ ] BigQuery linking (se houver)
- [ ] Teste em GA4 DebugView

## EVENTOS RECOMENDADOS
- `page_view` (automático)
- `scroll` (automático)
- `click` (outbound)
- `form_submit`
- `file_download`
- `video_start`, `video_complete`
- `lead` (custom)
- `purchase` (custom, com value + currency)

## PROHIBITED
- Nunca enviar PII (email, CPF, nome) em eventos
- Nunca duplicar tracking (GA4 + UA simultâneos)
- Nunca ignorar consent mode (LGPD/GDPR)
