-- =====================================================================
-- Achei República — coordenadas, segunda rodada
--
-- Rode DEPOIS do 28. Mesma regra do 24, 25 e 28: cada linha casou o
-- PRÉDIO da faculdade pelo nome no OpenStreetMap (amenity=university
-- ou college), e não a rua nem o CEP. Levantadas em 11/12/2026.
--
-- Três escolhas que merecem registro:
--
--   UFLA ............. ponto do "Campus Ufla" inteiro, que é grande.
--
--   FADMINAS ......... o mapa tem dois pontos com esse nome. Ficou o
--                      do campus na LMG-506, que é o prédio desenhado.
--                      O outro é só um alfinete na Av. Dr. Sílvio
--                      Menicucci. Confira se o campus é mesmo lá.
--
--   IFSULDEMINAS
--   Três Corações .... fica colado na UNINCOR, e é isso mesmo: o mapa
--                      mostra o campus dentro da área da universidade.
--
-- O que ainda fica sem coordenada, de propósito:
--
--   Pouso Alegre ......... INAPÓS, Zarns (não estão no mapa)
--   São S. do Paraíso .... Calafiori (só a avenida com o nome)
--   Lavras ............... FAGAMMON (só a rua com o nome)
--   Itajubá .............. FACESM (não está no mapa); Pitágoras/UNOPAR
--                          (é polo, sem prédio próprio no mapa)
--   Poços de Caldas ...... UEMG (não está no mapa)
--   Passos ............... UEMG, Atenas Passos e Atenas Sul de Minas.
--                          Há um único prédio "Faculdade Atenas", na
--                          Rua Oscar Cândido Moreira, 1000, e não dá
--                          para saber de qual das duas ele é.
--
-- Idempotente: rodar de novo não muda nada.
-- =====================================================================

update faculdades f
   set lat = n.lat, lng = n.lng
  from (values
    ('lavras',          'UFLA',           -21.227235, -44.973713),
    ('lavras',          'UNILAVRAS',      -21.246060, -44.994278),
    ('lavras',          'FADMINAS',       -21.309556, -44.935481),

    ('itajuba',         'UNIFEI',         -22.413256, -45.448828),
    ('itajuba',         'FEPI',           -22.429345, -45.448464),
    ('itajuba',         'FMIT',           -22.435465, -45.457331),
    ('itajuba',         'Wenceslau Braz', -22.421995, -45.450840),

    ('tres-coracoes',   'UNINCOR',        -21.692877, -45.259799),
    ('tres-coracoes',   'IFSULDEMINAS',   -21.692111, -45.259638),

    ('pocos-de-caldas', 'PUC Minas',      -21.799946, -46.599450),
    ('pocos-de-caldas', 'UNIFAL',         -21.820640, -46.662314),
    ('pocos-de-caldas', 'IFSULDEMINAS',   -21.837502, -46.559279),

    ('passos',          'IFSULDEMINAS',   -20.714575, -46.628170)
  ) as n(slug, sigla, lat, lng),
       cidades c
 where c.slug = n.slug
   and f.cidade_id = c.id
   and f.sigla = n.sigla;


-- =====================================================================
-- CONFERIR
--
--   select c.nome, f.sigla, f.lat, f.lng
--     from faculdades f join cidades c on c.id = f.cidade_id
--    where c.slug not in ('alfenas', 'belo-horizonte')
--    order by c.nome, f.sigla;
--
-- Esperado, depois do 28, 29 e 30: 36 faculdades nas 9 cidades, 26
-- com lat preenchido e 10 ainda em branco.
-- =====================================================================
