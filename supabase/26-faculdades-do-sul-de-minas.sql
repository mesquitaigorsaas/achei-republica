-- =====================================================================
-- Achei República — as faculdades das cidades do Sul de Minas
--
-- Rode DEPOIS do 25-alfenas-tem-dois-campi.sql.
--
-- ---------------------------------------------------------------------
-- O QUE MUDA
--
-- As cidades existem desde o 03-dados-iniciais.sql, mas só Alfenas e
-- Belo Horizonte tinham faculdade. Nas outras, o seletor "Perto de qual
-- faculdade?" do cadastro de vaga abria vazio. Todo select de faculdade
-- do site (cadastro, vitrine, filtros) lê esta tabela, então basta
-- inserir aqui. Nenhum HTML muda.
--
-- Alfenas fica como está: UNIFAL Sede, UNIFAL Santa Clara e UNIFENAS já
-- cobrem a lista (o 25 explica por que a UNIFAL tem duas linhas).
--
-- ---------------------------------------------------------------------
-- SEM COORDENADA, DE PROPÓSITO
--
-- lat e lng ficam nulos. O 24 e o 25 mostram o que acontece com uma
-- coordenada chutada (CEP que cai três quilômetros fora do lugar). A
-- coordenada de cada linha entra depois, buscada pelo NOME do prédio.
-- Enquanto não entra, a faculdade aparece no seletor normalmente e só
-- não tem a distância calculada.
--
-- ---------------------------------------------------------------------
-- A SIGLA É O QUE O ESTUDANTE LÊ
--
-- Ela aparece sozinha na ficha "Perto da faculdade", por isso tem de
-- ser curta e dizer qual é. Só leva o nome do campus quando há duas da
-- mesma instituição na cidade (Atenas, em Passos) ou quando a sigla
-- sozinha confundiria (UFLA Paraíso, que não é a UFLA de Lavras).
--
-- Idempotente: rodar de novo não duplica (confere cidade + sigla).
-- =====================================================================

insert into faculdades (cidade_id, nome, sigla)
select c.id, n.nome, n.sigla
from (values
    -- Machado
    ('machado',                  'IFSULDEMINAS',        'Instituto Federal do Sul de Minas Gerais — Campus Machado'),

    -- Varginha
    ('varginha',                 'UNIFAL',              'Universidade Federal de Alfenas — Campus Varginha'),
    ('varginha',                 'UNIS-MG',             'Centro Universitário do Sul de Minas'),
    ('varginha',                 'UNIFENAS',            'Universidade José do Rosário Vellano'),
    ('varginha',                 'FACECA',              'Faculdade CNEC Varginha'),
    ('varginha',                 'FADIVA',              'Faculdade de Direito de Varginha'),
    ('varginha',                 'CEFET-MG',            'Centro Federal de Educação Tecnológica de Minas Gerais'),

    -- Poços de Caldas
    ('pocos-de-caldas',          'PUC Minas',           'Pontifícia Universidade Católica de Minas Gerais'),
    ('pocos-de-caldas',          'UNIFAL',              'Universidade Federal de Alfenas — Campus Poços de Caldas'),
    ('pocos-de-caldas',          'IFSULDEMINAS',        'Instituto Federal do Sul de Minas Gerais — Campus Poços de Caldas'),
    ('pocos-de-caldas',          'UEMG',                'Universidade do Estado de Minas Gerais — Unidade Poços de Caldas'),

    -- Lavras
    ('lavras',                   'UFLA',                'Universidade Federal de Lavras'),
    ('lavras',                   'UNILAVRAS',           'Centro Universitário de Lavras'),
    ('lavras',                   'FADMINAS',            'Faculdade Adventista de Minas Gerais'),
    ('lavras',                   'FAGAMMON',            'Faculdade Presbiteriana Gammon'),

    -- Pouso Alegre
    ('pouso-alegre',             'UNIVÁS',              'Universidade do Vale do Sapucaí'),
    ('pouso-alegre',             'FDSM',                'Faculdade de Direito do Sul de Minas'),
    ('pouso-alegre',             'UNA',                 'Faculdade Una de Pouso Alegre'),
    ('pouso-alegre',             'INAPÓS',              'Instituto Nacional de Ensino Superior e Pós-Graduação Padre Gervásio'),
    ('pouso-alegre',             'IFSULDEMINAS',        'Instituto Federal do Sul de Minas Gerais — Campus Pouso Alegre'),
    ('pouso-alegre',             'Zarns',               'Faculdades Zarns'),

    -- Itajubá
    ('itajuba',                  'UNIFEI',              'Universidade Federal de Itajubá'),
    ('itajuba',                  'FEPI',                'Centro Universitário de Itajubá'),
    ('itajuba',                  'FACESM',              'Faculdade de Ciências Sociais Aplicadas do Sul de Minas'),
    ('itajuba',                  'FMIT',                'Faculdade de Medicina de Itajubá'),
    ('itajuba',                  'Wenceslau Braz',      'Faculdade Wenceslau Braz'),
    ('itajuba',                  'Pitágoras/UNOPAR',    'Pitágoras/UNOPAR'),

    -- Passos
    ('passos',                   'UEMG',                'Universidade do Estado de Minas Gerais — Unidade Passos'),
    ('passos',                   'IFSULDEMINAS',        'Instituto Federal do Sul de Minas Gerais — Campus Passos'),
    ('passos',                   'Atenas Passos',       'Faculdade Atenas Passos'),
    ('passos',                   'Atenas Sul de Minas', 'Faculdade Atenas Sul de Minas'),

    -- Três Corações
    ('tres-coracoes',            'UNINCOR',             'Universidade Vale do Rio Verde'),
    ('tres-coracoes',            'IFSULDEMINAS',        'Instituto Federal do Sul de Minas Gerais — Campus Três Corações'),

    -- São Sebastião do Paraíso
    ('sao-sebastiao-do-paraiso', 'UFLA Paraíso',        'Universidade Federal de Lavras — Campus Paraíso'),
    ('sao-sebastiao-do-paraiso', 'Libertas',            'Libertas — Faculdades Integradas'),
    ('sao-sebastiao-do-paraiso', 'Calafiori',           'Faculdade Calafiori')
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
-- Esperado: Alfenas 3, Itajubá 6, Lavras 4, Machado 1, Passos 4,
-- Poços de Caldas 4, Pouso Alegre 6, São Sebastião do Paraíso 3,
-- Três Corações 2, Varginha 6 (e Belo Horizonte como já estava).
--
-- Se alguma cidade da lista vier com 0, o slug dela não bateu com o
-- da tabela cidades. O join acima pula a linha em silêncio, sem erro.
-- =====================================================================
