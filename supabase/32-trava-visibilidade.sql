-- =====================================================================
-- Achei República — trava de visibilidade (decisão do Igor, 16/12/2026)
-- Vaga real só aparece na busca após o pagamento confirmado
-- (R$ 4,99 até preencher; quem pagou Destaque/Premium não deve o base).
-- Os cartões de exemplo da home são HTML fixo e NÃO são afetados.
-- Rode este arquivo inteiro no SQL Editor do Supabase.
-- Reversão: restaurar policy/função da versão do 04-anunciante.sql.
-- =====================================================================

alter table republicas add column if not exists anuncio_pago    boolean not null default false;
alter table republicas add column if not exists anuncio_pago_em timestamptz;

comment on column republicas.anuncio_pago is
    'DERIVADA de promocoes por gatilho. true = pagou o anuncio (base ou destaque). Escrever aqui nao tem efeito.';

-- destaque_vigente passa a ignorar o plano base (senao republicas.destaque
-- viraria 'gratuito' e o front tentaria desenhar selo inexistente)
create or replace function destaque_vigente(alvo uuid)
returns table (plano text, peso integer, ate timestamptz)
language sql stable security definer set search_path = public
as $$
    select pr.plano, pl.peso, pr.termina_em
      from promocoes pr
      join planos pl on pl.slug = pr.plano
     where pr.republica_id = alvo
       and pr.plano <> 'gratuito'
       and pr.status = 'ativa'
       and pr.termina_em > now()
     order by pl.peso desc, pr.termina_em desc
     limit 1;
$$;
revoke all on function destaque_vigente(uuid) from public, anon, authenticated;

-- Gatilho existente ganha o recalculo do anuncio_pago.
-- Pago = promocao aprovada (ativa ou expirada o rotulo), qualquer plano,
-- preco > 0, SEM olhar termina_em: vale ate preencher (preencher =
-- ativa=false, que ja some da busca). Aguardando/recusada/cancelada nao contam.
create or replace function sincronizar_destaque()
returns trigger language plpgsql security definer set search_path = public
as $$
declare vigente record;
begin
    select * into vigente from destaque_vigente(new.id);
    if new.ativa and new.status = 'publicada' and vigente.plano is not null then
        new.destaque := vigente.plano; new.destaque_peso := vigente.peso; new.destaque_ate := vigente.ate;
    else
        new.destaque := null; new.destaque_peso := 0; new.destaque_ate := null;
    end if;

    select min(coalesce(comeca_em, criada_em)) into new.anuncio_pago_em
      from promocoes
     where republica_id = new.id
       and status in ('ativa','expirada')
       and preco_centavos > 0;
    new.anuncio_pago := new.anuncio_pago_em is not null;
    return new;
end $$;

-- Base e destaque podem coexistir; um de cada tipo por vez
-- (sem isto, pagar o base impediria comprar Destaque/Premium)
drop index if exists idx_promocao_ativa_unica;
create unique index if not exists idx_promocao_destaque_ativa_unica
    on promocoes (republica_id) where status = 'ativa' and plano <> 'gratuito';
create unique index if not exists idx_promocao_base_ativa_unica
    on promocoes (republica_id) where status = 'ativa' and plano = 'gratuito';

-- Backfill: tocar cada vaga dispara o recalculo
update republicas set atualizada_em = now();

-- A TRAVA (RLS): publico so ve ativa + publicada + PAGA; dono ve a sua
drop policy if exists republicas_leitura on republicas;
create policy republicas_leitura on republicas
    for select using ((ativa and status = 'publicada' and anuncio_pago)
                      or auth.uid() = dono_id);

-- Tabelas filhas (fotos/marcas/cursos) acompanham a mesma regra
create or replace function republica_visivel(alvo uuid)
returns boolean language sql security invoker stable as $$
    select exists (select 1 from republicas r
                    where r.id = alvo
                      and ((r.ativa and r.status = 'publicada' and r.anuncio_pago)
                           or r.dono_id = auth.uid()));
$$;

-- Conferencia (rodar depois, no SQL Editor):
-- select count(*) filter (where ativa and status='publicada') as no_ar,
--        count(*) filter (where ativa and status='publicada' and anuncio_pago) as ficam,
--        count(*) filter (where ativa and status='publicada' and not anuncio_pago) as somem
--   from republicas;
