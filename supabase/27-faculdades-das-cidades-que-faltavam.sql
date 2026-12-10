-- =====================================================================
-- Achei República — as quatro cidades que ainda estavam sem faculdade
--
-- Rode DEPOIS do 26-faculdades-do-sul-de-minas.sql.
--
-- ---------------------------------------------------------------------
-- O QUE MUDA
--
-- Campos Gerais, Guaxupé, Muzambinho e Santa Rita do Sapucaí existem
-- desde o 03-dados-iniciais.sql, mas o seletor "Perto de qual
-- faculdade?" abria vazio nelas. Entra aqui só ensino superior
-- PRESENCIAL, que é o que leva alguém a morar numa república.
--
-- ---------------------------------------------------------------------
-- O QUE FICOU DE FORA, E POR QUÊ (pesquisado em 10/12/2026)
--
--   Guaxupé ... UNOPAR/Anhanguera, Multivix, UFBRA, Unicorp e outras
--               aparecem nos guias da cidade, mas são polos de EAD.
--               Ninguém se muda para estudar a distância.
--
--   Santa Rita do Sapucaí ... a ETE (Escola Técnica de Eletrônica) é
--               ensino MÉDIO técnico, não superior. Muita gente de fora
--               mora em república para estudar lá, então pode valer
--               entrar. Fica para decidir, não por chute.
--
-- lat e lng ficam nulos, como no 26. A coordenada entra depois, pelo
-- NOME do prédio (ver 24 e 25).
--
-- Idempotente: rodar de novo não duplica (confere cidade + sigla).
-- =====================================================================

insert into faculdades (cidade_id, nome, sigla)
select c.id, n.nome, n.sigla
from (values
    -- Campos Gerais
    ('campos-gerais',          'FACICA',       'Faculdade de Ciências e Tecnologias de Campos Gerais'),

    -- Guaxupé
    ('guaxupe',                'UNIFEG',       'Centro Universitário da Fundação Educacional Guaxupé'),

    -- Muzambinho
    ('muzambinho',             'IFSULDEMINAS', 'Instituto Federal do Sul de Minas Gerais — Campus Muzambinho'),

    -- Santa Rita do Sapucaí
    ('santa-rita-do-sapucai',  'Inatel',       'Instituto Nacional de Telecomunicações'),
    ('santa-rita-do-sapucai',  'FAI',          'Centro de Ensino Superior em Gestão, Tecnologia e Educação')
) as n(slug, sigla, nome)
join cidades c on c.slug = n.slug
where not exists (
    select 1 from faculdades x
     where x.cidade_id = c.id and x.sigla = n.sigla
);


-- =====================================================================
-- CONFERIR
--
--   select c.nome as cidade, count(f.id) as faculdades
--     from cidades c left join faculdades f on f.cidade_id = c.id
--    group by c.nome order by c.nome;
--
-- Esperado: Campos Gerais 1, Guaxupé 1, Muzambinho 1, Santa Rita do
-- Sapucaí 2. Depois disto, nenhuma cidade fica com 0.
-- =====================================================================
