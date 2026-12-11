-- =====================================================================
-- Achei República — coordenadas das faculdades do 26
--
-- Rode DEPOIS do 26-faculdades-do-sul-de-minas.sql. Pode rodar antes ou
-- depois do 29: o 29 tira Campos Gerais, Guaxupé, Muzambinho e Santa
-- Rita do Sapucaí, e este script não toca em nenhuma delas.
--
-- (Em 10/12 este script também incluía a ETE de Santa Rita e a
-- coordenada do IFSULDEMINAS Muzambinho. Saíram em 11/12, antes de o
-- script ser rodado, porque o site ficou só com as 10 cidades da lista
-- enviada em 10/12 e Belo Horizonte.)
--
-- ---------------------------------------------------------------------
-- 1. COORDENADAS: SÓ O QUE VEIO DO PRÓPRIO PRÉDIO
--
-- Levantadas em 10/12/2026 no OpenStreetMap. Cada linha abaixo casou o
-- PRÉDIO pelo nome (amenity=university/college), e não a rua nem o
-- CEP. É a mesma regra do 24 e do 25.
--
-- Três escolhas que merecem registro:
--
--   UNIS-MG ...... o grupo tem mais de um prédio em Varginha. Ficou a
--                  Cidade Universitária (Av. Alzira Barra Gazzola, 650),
--                  que concentra os cursos. O "UNIS campus 1", no
--                  Centro, ficou de fora.
--
--   UNIVÁS ....... ficou a Unidade Fátima (Av. Prefeito Tuany Toledo,
--                  470), o campus principal.
--
--   UNIFENAS
--   Varginha ..... o único prédio mapeado é o da Odontologia. Confira se
--                  é lá que fica o resto dos cursos.
--
-- ---------------------------------------------------------------------
-- 2. O QUE FICOU SEM COORDENADA, DE PROPÓSITO
--
-- Os serviços públicos de mapa (Overpass, Nominatim, Photon) estavam
-- sobrecarregados na noite do levantamento. Melhor nulo que chutado:
-- uma coordenada errada faz o site prometer "perto" para uma casa
-- longe. Faltam, para uma próxima rodada:
--
--   Pouso Alegre ......... INAPÓS, Zarns
--   São S. do Paraíso .... Calafiori
--   Poços de Caldas ...... todas as 4
--   Lavras ............... todas as 4
--   Itajubá .............. todas as 6
--   Passos ............... todas as 4
--   Três Corações ........ as 2
--
-- Idempotente: rodar de novo não muda nada.
-- =====================================================================


-- As coordenadas -----------------------------------------------------
update faculdades f
   set lat = n.lat, lng = n.lng
  from (values
    ('machado',                  'IFSULDEMINAS', -21.700430, -45.887968),

    ('varginha',                 'UNIFAL',       -21.575950, -45.412975),
    ('varginha',                 'UNIS-MG',      -21.574238, -45.478431),
    ('varginha',                 'UNIFENAS',     -21.576169, -45.443674),
    ('varginha',                 'FACECA',       -21.561926, -45.442932),
    ('varginha',                 'FADIVA',       -21.560163, -45.444724),
    ('varginha',                 'CEFET-MG',     -21.549397, -45.418669),

    ('pouso-alegre',             'UNIVÁS',       -22.219708, -45.916072),
    ('pouso-alegre',             'FDSM',         -22.227893, -45.940787),
    ('pouso-alegre',             'UNA',          -22.229662, -45.934349),
    ('pouso-alegre',             'IFSULDEMINAS', -22.291929, -45.921368),

    ('sao-sebastiao-do-paraiso', 'UFLA Paraíso', -20.897039, -46.990998),
    ('sao-sebastiao-do-paraiso', 'Libertas',     -20.921078, -46.977143)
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
-- Esperado: 13 linhas com lat preenchido.
-- =====================================================================
