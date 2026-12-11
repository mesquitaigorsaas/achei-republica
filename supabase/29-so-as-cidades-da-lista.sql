-- =====================================================================
-- Achei República — o site fica só com as cidades da lista
--
-- Ficam: Alfenas, Machado, Varginha, Poços de Caldas, Lavras, Pouso
-- Alegre, Itajubá, Passos, Três Corações, São Sebastião do Paraíso e
-- Belo Horizonte, cada uma com as faculdades que já estão no banco.
--
-- Saem: Campos Gerais, Guaxupé, Muzambinho e Santa Rita do Sapucaí,
-- com as faculdades que o 27 pôs nelas (FACICA, UNIFEG, IFSULDEMINAS
-- Muzambinho, Inatel e FAI).
--
-- Conferido pela API em 11/12/2026: nenhuma das quatro tem república
-- nem item de classificado. Mesmo assim o script não apaga anúncio de
-- ninguém: se aparecer uma república numa delas, ele para com erro e
-- não muda nada.
--
-- Idempotente: rodar de novo não muda nada.
-- =====================================================================

begin;

-- Trava: não apaga cidade que tenha república.
do $$
begin
    if exists (
        select 1 from republicas r join cidades c on c.id = r.cidade_id
         where c.slug in ('campos-gerais', 'guaxupe', 'muzambinho',
                          'santa-rita-do-sapucai')
    ) then
        raise exception 'Há república cadastrada numa das cidades que iam sair. Nada foi apagado.';
    end if;
end $$;

-- Perfil de estudante que tenha escolhido uma dessas faculdades fica
-- sem faculdade, em vez de travar a exclusão.
update perfis set faculdade_id = null
 where faculdade_id in (
     select f.id from faculdades f join cidades c on c.id = f.cidade_id
      where c.slug in ('campos-gerais', 'guaxupe', 'muzambinho',
                       'santa-rita-do-sapucai')
 );

-- As faculdades saem junto com a cidade (on delete cascade).
delete from cidades
 where slug in ('campos-gerais', 'guaxupe', 'muzambinho',
                'santa-rita-do-sapucai');

commit;


-- =====================================================================
-- CONFERIR
--
--   select c.nome, count(f.id) as faculdades
--     from cidades c left join faculdades f on f.cidade_id = c.id
--    group by c.nome order by c.nome;
--
-- Esperado: 11 cidades. Alfenas 3, Belo Horizonte 30, Itajubá 6,
-- Lavras 4, Machado 1, Passos 4, Poços de Caldas 4, Pouso Alegre 6,
-- São Sebastião do Paraíso 3, Três Corações 2, Varginha 6.
-- =====================================================================
