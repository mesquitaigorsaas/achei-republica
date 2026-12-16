-- =====================================================================
-- Achei República — anúncio base passa a custar R$ 4,99 até preencher
-- Decisão do Igor em 16/12/2026. Pagamento único via Pix (Mercado Pago),
-- pelo mesmo fluxo dos destaques (criar-pagamento + mercado-pago-avisa).
-- O slug continua 'gratuito' por histórico (chave estrangeira de
-- promocoes.plano); muda nome, preço e chamada. Para quem procura,
-- continua grátis.
-- Rode este arquivo no SQL Editor do Supabase e faça deploy da função
-- criar-pagamento atualizada. Confira:
--   select slug, nome, preco_centavos/100.0, ativo from planos order by ordem;
-- =====================================================================

update planos
   set nome = 'Anúncio',
       preco_centavos = 499,
       chamada = 'Anuncie até a vaga preencher'
 where slug = 'gratuito';
