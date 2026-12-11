-- =====================================================================
-- Achei República — coordenadas das faculdades do 26 e 27, e a ETE
--
-- Rode DEPOIS do 27-faculdades-das-cidades-que-faltavam.sql.
--
-- ---------------------------------------------------------------------
-- 1. A ETE ENTRA
--
-- A Escola Técnica de Eletrônica Francisco Moreira da Costa é ensino
-- médio técnico, e não faculdade. Entra mesmo assim: muita gente de
-- fora muda para Santa Rita do Sapucaí para estudar lá, e mora em
-- república. Sem coordenada por enquanto (ver o item 3).
--
-- ---------------------------------------------------------------------
-- 2. COORDENADAS: SÓ O QUE VEIO DO PRÓPRIO PRÉDIO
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
-- 3. O QUE FICOU SEM COORDENADA, DE PROPÓSITO
--
-- Os serviços públicos de mapa (Overpass, Nominatim, Photon) estavam
-- sobrecarregados na noite do levantamento. Melhor nulo que chutado:
-- uma coordenada errada faz o site prometer "perto" para uma casa
-- longe. Faltam, para uma próxima rodada:
--
--   Pouso Alegre ......... INAPÓS, Zarns
--   São S. do Paraíso .... Calafiori
--   Campos Gerais ........ FACICA (só a rua foi encontrada, não o prédio)
--   Santa Rita ........... Inatel, FAI, ETE
--   Guaxupé .............. UNIFEG
--   Poços de Caldas ...... todas as 4
--   Lavras ............... todas as 4
--   Itajubá .............. todas as 6
--   Passos ............... todas as 4
--   Três Corações ........ as 2
--
-- Idempotente: rodar de novo não duplica a ETE nem muda nada.
-- =====================================================================


-- 1. A ETE ------------------------------------------------------------
insert into faculdades (cidade_id, nome, sigla)
select c.id, 'Escola Técnica de Eletrônica Francisco Moreira da Costa', 'ETE'
  from cidades c
 where c.slug = 'santa-rita-do-sapucai'
   and not exists (
       select 1 from faculdades x where x.cidade_id = c.id and x.sigla = 'ETE'
   );


-- 2. As coordenadas ---------------------------------------------------
update faculdades f
   set lat = n.lat, lng = n.lng
  from (values
    ('machado',                  'IFSULDEMINAS', -21.700430, -45.887968),
    ('muzambinho',               'IFSULDEMINAS', -21.350926, -46.527416),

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
-- Esperado: 14 linhas com lat preenchido, e a ETE em Santa Rita do
-- Sapucaí (sem lat).
-- =====================================================================
