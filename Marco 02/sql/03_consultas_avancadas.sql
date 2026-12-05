-- =============================================================================
-- EventOS (Marco 2 - OCRA) - Consultas Avancadas (Q31 a Q50)
-- Padrao: ISO/IEC 9075 (SQL ANSI) | Qualificacao explicita do esquema eventos
-- Regra 8: Minimo de 3 tabelas E pelo menos 3 entre SUB-CONSULTAS, JOIN, GROUP BY, WINDOW e COUNT
-- Regra 9: Cada consulta explicitamente associada a requisito(s) com justificativa
-- =============================================================================

-- Q31 | Requisitos: RF12, RF13, RF15, RF26.iv | Tabelas: 5 | Recursos: SUB-CONSULTA, JOIN, GROUP BY, COUNT
-- Justificativa: Apura a receita liquida de pagamentos confirmados por edicao desconsiderando inscricoes que sofreram cancelamento.
SELECT
    ev.sg_evento,
    ed.cp_id_edicao,
    ed.ano_edicao,
    ed.uf_evento,
    COUNT(pag.cp_id_pagamento) AS qtd_pagamentos,
    SUM(pag.vl_pagamento) AS receita_liquida_confirmada
FROM eventos.tbl_evento ev
JOIN eventos.tbl_edicao_evento ed ON ed.ce_evento = ev.cp_id_evento
JOIN eventos.tbl_inscricao i ON i.ce_edicao = ed.cp_id_edicao
JOIN eventos.tbl_pagamento pag ON pag.ce_inscricao = i.cp_id_inscricao
WHERE pag.status_pagamento = 'CONFIRMADO'
  AND NOT EXISTS (
      SELECT 1
      FROM eventos.tbl_cancelamento can
      WHERE can.ce_inscricao = i.cp_id_inscricao
  )
GROUP BY
    ev.sg_evento,
    ed.cp_id_edicao,
    ed.ano_edicao,
    ed.uf_evento
ORDER BY receita_liquida_confirmada DESC, ed.cp_id_edicao ASC;

-- Q32 | Requisitos: RF18, RF19, RF26.viii | Tabelas: 6 | Recursos: SUB-CONSULTA, JOIN, GROUP BY, COUNT
-- Justificativa: Identifica trabalhos cientificos aceitos que ainda nao possuem cobertura financeira ativa vinculada a uma inscricao paga ou concluida.
SELECT
    ed.cp_id_edicao,
    ed.ano_edicao,
    tr.tp_trabalho,
    COUNT(DISTINCT tr.cp_id_trabalho) AS qtd_trabalhos_sem_cobertura_paga,
    COUNT(au.ce_pessoa) AS qtd_autores_envolvidos
FROM eventos.tbl_edicao_evento ed
JOIN eventos.tbl_trabalho tr ON tr.ce_edicao = ed.cp_id_edicao
JOIN eventos.tbl_autoria au ON au.ce_trabalho = tr.cp_id_trabalho
JOIN eventos.tbl_pessoa p ON p.cp_id_pessoa = au.ce_pessoa
WHERE tr.status_trabalho = 'ACEITO'
  AND NOT EXISTS (
      SELECT 1
      FROM eventos.tbl_cobertura_trabalho cob
      JOIN eventos.tbl_inscricao i ON i.cp_id_inscricao = cob.ce_inscricao
      WHERE cob.ce_trabalho = tr.cp_id_trabalho
        AND cob.status_cobertura = 'ATIVA'
        AND i.status_inscricao IN ('PAGA', 'CONCLUIDA')
  )
GROUP BY
    ed.cp_id_edicao,
    ed.ano_edicao,
    tr.tp_trabalho
ORDER BY qtd_trabalhos_sem_cobertura_paga DESC, ed.cp_id_edicao ASC;

-- Q33 | Requisitos: RF20, RF21, RF22, RF26.ix | Tabelas: 6 | Recursos: SUB-CONSULTA, JOIN, GROUP BY, COUNT
-- Justificativa: Contabiliza por edicao e categoria os participantes aptos a certificacao (inscricao quitada, credenciamento e presenca confirmados).
SELECT
    ed.cp_id_edicao,
    ed.tp_criterio_certificado,
    cat.nm_categoria,
    COUNT(i.cp_id_inscricao) AS participantes_aptos
FROM eventos.tbl_edicao_evento ed
JOIN eventos.tbl_inscricao i ON i.ce_edicao = ed.cp_id_edicao
JOIN eventos.tbl_categoria_inscricao cat ON cat.cp_id_categoria = i.ce_categoria
JOIN eventos.tbl_pessoa p ON p.cp_id_pessoa = i.ce_pessoa
WHERE i.status_inscricao IN ('PAGA', 'CONCLUIDA')
  AND EXISTS (
      SELECT 1
      FROM eventos.tbl_credenciamento cr
      WHERE cr.ce_inscricao = i.cp_id_inscricao
  )
  AND EXISTS (
      SELECT 1
      FROM eventos.tbl_presenca pr
      WHERE pr.ce_inscricao = i.cp_id_inscricao
  )
GROUP BY
    ed.cp_id_edicao,
    ed.tp_criterio_certificado,
    cat.nm_categoria
ORDER BY participantes_aptos DESC, ed.cp_id_edicao ASC;

-- Q34 | Requisitos: RF10, RF11, RE2, RF29 | Tabelas: 4 | Recursos: SUB-CONSULTA, JOIN, GROUP BY, COUNT
-- Justificativa: Lista atividades com vagas limitadas que possuem participantes aguardando na fila de espera e totaliza os matriculados ativos.
SELECT
    ed.cp_id_edicao,
    at.cp_id_atividade,
    at.nm_atividade,
    at.tp_atividade,
    COUNT(ia.cp_id_inscricao_atividade) AS matriculados_ativos
FROM eventos.tbl_edicao_evento ed
JOIN eventos.tbl_atividade at ON at.ce_edicao = ed.cp_id_edicao
JOIN eventos.tbl_inscricao_atividade ia ON ia.ce_atividade = at.cp_id_atividade
WHERE ia.status_item = 'ATIVO'
  AND EXISTS (
      SELECT 1
      FROM eventos.tbl_lista_espera le
      WHERE le.ce_atividade = at.cp_id_atividade
        AND le.status_espera = 'AGUARDANDO'
  )
GROUP BY
    ed.cp_id_edicao,
    at.cp_id_atividade,
    at.nm_atividade,
    at.tp_atividade
ORDER BY matriculados_ativos DESC, at.cp_id_atividade ASC;

-- Q35 | Requisitos: RF16, RF17, RF26.vi | Tabelas: 5 | Recursos: SUB-CONSULTA, JOIN, GROUP BY, COUNT
-- Justificativa: Concilia o uso de beneficios institucionais que efetivamente geraram lancamento de desconto nao estornado nos itens financeiros.
SELECT
    inst.nm_instituicao,
    inst.uf_instituicao,
    ben.tp_beneficio,
    COUNT(ub.cp_id_uso_beneficio) AS total_beneficios_conciliados,
    SUM(ub.vl_desconto_aplicado) AS soma_descontos
FROM eventos.tbl_instituicao inst
JOIN eventos.tbl_beneficio_institucional ben ON ben.ce_instituicao = inst.cp_id_instituicao
JOIN eventos.tbl_uso_beneficio ub ON ub.ce_beneficio = ben.cp_id_beneficio
JOIN eventos.tbl_inscricao i ON i.cp_id_inscricao = ub.ce_inscricao
WHERE EXISTS (
      SELECT 1
      FROM eventos.tbl_item_financeiro it
      WHERE it.ce_uso_beneficio = ub.cp_id_uso_beneficio
        AND it.tp_item = 'DESCONTO_BENEFICIO'
        AND it.ind_estornado = FALSE
  )
GROUP BY
    inst.cp_id_instituicao,
    inst.nm_instituicao,
    inst.uf_instituicao,
    ben.tp_beneficio
ORDER BY total_beneficios_conciliados DESC, inst.nm_instituicao ASC;

-- Q36 | Requisitos: RF6, RF12, RF27 | Tabelas: 4 | Recursos: SUB-CONSULTA, JOIN, GROUP BY, COUNT
-- Justificativa: Apura por edicao e categoria as inscricoes confirmadas cujo valor total supera a media geral das inscricoes confirmadas no sistema.
SELECT
    ed.cp_id_edicao,
    ed.ano_edicao,
    cat.nm_categoria,
    COUNT(i.cp_id_inscricao) AS qtd_acima_media,
    AVG(i.vl_total_inscricao) AS media_categoria
FROM eventos.tbl_edicao_evento ed
JOIN eventos.tbl_inscricao i ON i.ce_edicao = ed.cp_id_edicao
JOIN eventos.tbl_categoria_inscricao cat ON cat.cp_id_categoria = i.ce_categoria
JOIN eventos.tbl_preco_inscricao pr ON pr.cp_id_preco = i.ce_preco
WHERE i.status_inscricao IN ('PAGA', 'CONCLUIDA')
  AND i.vl_total_inscricao > (
      SELECT AVG(i_med.vl_total_inscricao)
      FROM eventos.tbl_inscricao i_med
      WHERE i_med.status_inscricao IN ('PAGA', 'CONCLUIDA')
  )
GROUP BY
    ed.cp_id_edicao,
    ed.ano_edicao,
    cat.nm_categoria
ORDER BY qtd_acima_media DESC, ed.cp_id_edicao ASC;

-- Q37 | Requisitos: RF8, RF9, RF26.xii | Tabelas: 5 | Recursos: SUB-CONSULTA, JOIN, GROUP BY, COUNT
-- Justificativa: Identifica inscricoes em categorias que exigem comprovacao documental e que ainda possuem documentos pendentes ou rejeitados.
SELECT
    ed.uf_evento,
    cat.nm_categoria,
    i.status_inscricao,
    COUNT(i.cp_id_inscricao) AS inscricoes_com_pendencia
FROM eventos.tbl_edicao_evento ed
JOIN eventos.tbl_inscricao i ON i.ce_edicao = ed.cp_id_edicao
JOIN eventos.tbl_categoria_inscricao cat ON cat.cp_id_categoria = i.ce_categoria
JOIN eventos.tbl_pessoa p ON p.cp_id_pessoa = i.ce_pessoa
WHERE cat.ind_exige_comprovacao = TRUE
  AND EXISTS (
      SELECT 1
      FROM eventos.tbl_documento_comprovacao doc
      WHERE doc.ce_inscricao = i.cp_id_inscricao
        AND doc.status_documento IN ('PENDENTE', 'REJEITADO')
  )
GROUP BY
    ed.uf_evento,
    cat.nm_categoria,
    i.status_inscricao
ORDER BY inscricoes_com_pendencia DESC, ed.uf_evento ASC;

-- Q38 | Requisitos: RE1, RF13, RF26.iv | Tabelas: 5 | Recursos: SUB-CONSULTA, JOIN, GROUP BY, COUNT
-- Justificativa: Soma o aporte de patrocinios das cotas DIAMANTE e OURO em edicoes com receita de inscricoes ja confirmada em pagamento.
SELECT
    ed.cp_id_edicao,
    ed.uf_evento,
    pat.tp_cota,
    COUNT(pat.cp_id_patrocinio) AS qtd_patrocinadores,
    SUM(pat.vl_patrocinio) AS total_patrocinio
FROM eventos.tbl_edicao_evento ed
JOIN eventos.tbl_patrocinio pat ON pat.ce_edicao = ed.cp_id_edicao
JOIN eventos.tbl_instituicao inst ON inst.cp_id_instituicao = pat.ce_instituicao
WHERE pat.tp_cota IN ('DIAMANTE', 'OURO')
  AND ed.cp_id_edicao IN (
      SELECT i.ce_edicao
      FROM eventos.tbl_inscricao i
      JOIN eventos.tbl_pagamento pag ON pag.ce_inscricao = i.cp_id_inscricao
      WHERE pag.status_pagamento = 'CONFIRMADO'
      GROUP BY i.ce_edicao
      HAVING SUM(pag.vl_pagamento) > 20000.00
  )
GROUP BY
    ed.cp_id_edicao,
    ed.uf_evento,
    pat.tp_cota
ORDER BY total_patrocinio DESC, ed.cp_id_edicao ASC;

-- Q39 | Requisitos: RE3, RF10, RF21 | Tabelas: 5 | Recursos: SUB-CONSULTA, JOIN, GROUP BY, COUNT
-- Justificativa: Calcula a media de avaliacoes positivas (nota >= 4) submetidas por participantes cuja presenca foi validada via QRCODE.
SELECT
    ed.uf_evento,
    at.tp_atividade,
    COUNT(av.cp_id_avaliacao) AS qtd_avaliacoes_positivas,
    AVG(av.nr_nota) AS media_nota
FROM eventos.tbl_edicao_evento ed
JOIN eventos.tbl_atividade at ON at.ce_edicao = ed.cp_id_edicao
JOIN eventos.tbl_inscricao_atividade ia ON ia.ce_atividade = at.cp_id_atividade
JOIN eventos.tbl_avaliacao_atividade av ON av.ce_inscricao_atividade = ia.cp_id_inscricao_atividade
WHERE av.nr_nota >= 4
  AND EXISTS (
      SELECT 1
      FROM eventos.tbl_presenca pr
      WHERE pr.ce_inscricao = ia.ce_inscricao
        AND pr.tp_origem_registro = 'QRCODE'
  )
GROUP BY
    ed.uf_evento,
    at.tp_atividade
ORDER BY qtd_avaliacoes_positivas DESC, ed.uf_evento ASC;

-- Q40 | Requisitos: RF3, RF4, RF7, RF12 | Tabelas: 5 | Recursos: SUB-CONSULTA, JOIN, GROUP BY, COUNT
-- Justificativa: Soma os itens financeiros nao estornados cobrados de participantes que possuem vinculo de associacao a SBTC registrado.
SELECT
    p.uf_pessoa,
    ed.modalidade_evento,
    COUNT(it.cp_id_item) AS total_itens_cobrados,
    SUM(it.vl_item) AS valor_total_itens
FROM eventos.tbl_pessoa p
JOIN eventos.tbl_inscricao i ON i.ce_pessoa = p.cp_id_pessoa
JOIN eventos.tbl_edicao_evento ed ON ed.cp_id_edicao = i.ce_edicao
JOIN eventos.tbl_item_financeiro it ON it.ce_inscricao = i.cp_id_inscricao
WHERE it.ind_estornado = FALSE
  AND EXISTS (
      SELECT 1
      FROM eventos.tbl_associacao_sbtc assoc
      WHERE assoc.ce_pessoa = p.cp_id_pessoa
        AND assoc.dt_fim_vigencia >= CAST(i.dt_inscricao AS DATE)
  )
GROUP BY
    p.uf_pessoa,
    ed.modalidade_evento
ORDER BY valor_total_itens DESC, p.uf_pessoa ASC;

-- Q41 | Requisitos: RF1, RF2, RF26.i | Tabelas: 3 | Recursos: SUB-CONSULTA, JOIN, GROUP BY, COUNT
-- Justificativa: Conta inscritos em edicoes co-localizadas cuja edicao agregadora ocorre em modalidade presencial.
SELECT
    ev.sg_evento,
    ed.cp_id_edicao,
    ed.ce_edicao_agregadora,
    COUNT(i.cp_id_inscricao) AS inscritos_edicao
FROM eventos.tbl_evento ev
JOIN eventos.tbl_edicao_evento ed ON ed.ce_evento = ev.cp_id_evento
JOIN eventos.tbl_inscricao i ON i.ce_edicao = ed.cp_id_edicao
WHERE ed.ce_edicao_agregadora IN (
      SELECT ed_pai.cp_id_edicao
      FROM eventos.tbl_edicao_evento ed_pai
      WHERE ed_pai.modalidade_evento = 'PRESENCIAL'
  )
GROUP BY
    ev.sg_evento,
    ed.cp_id_edicao,
    ed.ce_edicao_agregadora
ORDER BY inscritos_edicao DESC;

-- Q42 | Requisitos: RF13, RF14, RF26.v | Tabelas: 3 | Recursos: SUB-CONSULTA, JOIN, GROUP BY, COUNT, WINDOW
-- Justificativa: Analisa pagamentos confirmados de inscricoes que tiveram pelo menos uma tentativa anterior recusada ou expirada, com ranking por UF.
SELECT
    ed.uf_evento,
    p.tp_pagamento,
    COUNT(p.cp_id_pagamento) AS pagamentos_recuperados,
    SUM(p.vl_pagamento) AS receita_recuperada,
    RANK() OVER (ORDER BY SUM(p.vl_pagamento) DESC) AS ranking_receita
FROM eventos.tbl_edicao_evento ed
JOIN eventos.tbl_inscricao i ON i.ce_edicao = ed.cp_id_edicao
JOIN eventos.tbl_pagamento p ON p.ce_inscricao = i.cp_id_inscricao
WHERE p.status_pagamento = 'CONFIRMADO'
  AND EXISTS (
      SELECT 1
      FROM eventos.tbl_pagamento p_falha
      WHERE p_falha.ce_inscricao = i.cp_id_inscricao
        AND p_falha.status_pagamento IN ('RECUSADO', 'EXPIRADO')
  )
GROUP BY
    ed.uf_evento,
    p.tp_pagamento
ORDER BY ranking_receita ASC;

-- Q43 | Requisitos: RF18, RF19 | Tabelas: 5 | Recursos: SUB-CONSULTA, JOIN, GROUP BY, COUNT
-- Justificativa: Contabiliza trabalhos publicados cujo autor correspondente possui vinculo com instituicao associada a SBTC.
SELECT
    inst.uf_instituicao,
    inst.tp_instituicao,
    tr.tp_trabalho,
    COUNT(DISTINCT tr.cp_id_trabalho) AS qtd_trabalhos
FROM eventos.tbl_instituicao inst
JOIN eventos.tbl_vinculo_institucional vi ON vi.ce_instituicao = inst.cp_id_instituicao
JOIN eventos.tbl_autoria au ON au.ce_pessoa = vi.ce_pessoa
JOIN eventos.tbl_trabalho tr ON tr.cp_id_trabalho = au.ce_trabalho
WHERE au.ind_autor_correspondente = TRUE
  AND inst.ind_associada_sbtc = TRUE
  AND EXISTS (
      SELECT 1
      FROM eventos.tbl_cobertura_trabalho cob
      WHERE cob.ce_trabalho = tr.cp_id_trabalho
        AND cob.status_cobertura = 'ATIVA'
  )
GROUP BY
    inst.uf_instituicao,
    inst.tp_instituicao,
    tr.tp_trabalho
ORDER BY qtd_trabalhos DESC;

-- Q44 | Requisitos: RF24, RF22 | Tabelas: 5 | Recursos: SUB-CONSULTA, JOIN, GROUP BY, COUNT
-- Justificativa: Quantifica membros da comissao organizadora por papel e UF que ja receberam certificado valido na edicao.
SELECT
    pa.nm_papel,
    ed.uf_evento,
    COUNT(co.ce_pessoa) AS organizadores_certificados
FROM eventos.tbl_comissao_organizadora co
JOIN eventos.tbl_papel_organizacao pa ON pa.cp_id_papel = co.ce_papel
JOIN eventos.tbl_pessoa p ON p.cp_id_pessoa = co.ce_pessoa
JOIN eventos.tbl_edicao_evento ed ON ed.cp_id_edicao = co.ce_edicao
WHERE EXISTS (
      SELECT 1
      FROM eventos.tbl_certificado cert
      WHERE cert.ce_pessoa = co.ce_pessoa
        AND cert.ce_edicao = co.ce_edicao
        AND cert.ind_revogado = FALSE
  )
GROUP BY
    pa.nm_papel,
    ed.uf_evento
ORDER BY organizadores_certificados DESC;

-- Q45 | Requisitos: RF23, RF30 | Tabelas: 5 | Recursos: SUB-CONSULTA, JOIN, GROUP BY, COUNT
-- Justificativa: Contabiliza aceites de termos obrigatorios entre participantes ainda nao anonimizados que possuem inscricao concluida.
SELECT
    ed.modalidade_evento,
    t.nm_termo,
    t.nr_versao,
    COUNT(at.cp_id_aceite) AS aceites_confirmados
FROM eventos.tbl_termo t
JOIN eventos.tbl_aceite_termo at ON at.ce_termo = t.cp_id_termo
JOIN eventos.tbl_inscricao i ON i.cp_id_inscricao = at.ce_inscricao
JOIN eventos.tbl_edicao_evento ed ON ed.cp_id_edicao = i.ce_edicao
WHERE at.ind_aceito = TRUE
  AND t.ind_obrigatorio = TRUE
  AND i.ce_pessoa IN (
      SELECT p.cp_id_pessoa
      FROM eventos.tbl_pessoa p
      WHERE p.ind_anonimizada = FALSE
  )
GROUP BY
    ed.modalidade_evento,
    t.nm_termo,
    t.nr_versao
ORDER BY aceites_confirmados DESC;

-- Q46 | Requisitos: RF15, RE4, RF26.iv | Tabelas: 4 | Recursos: SUB-CONSULTA, JOIN, GROUP BY, COUNT
-- Justificativa: Agrupa cancelamentos com valor de reembolso acima da media geral por perfil de usuario responsavel e percentual de politica.
SELECT
    ua.tp_perfil,
    pol.pc_reembolso,
    COUNT(can.cp_id_cancelamento) AS qtd_cancelamentos_altos,
    SUM(can.vl_reembolso) AS soma_reembolsos
FROM eventos.tbl_cancelamento can
JOIN eventos.tbl_politica_reembolso pol ON pol.cp_id_politica = can.ce_politica
JOIN eventos.tbl_inscricao i ON i.cp_id_inscricao = can.ce_inscricao
JOIN eventos.tbl_usuario_admin ua ON ua.cp_id_usuario = can.ce_usuario_responsavel
WHERE can.vl_reembolso > (
      SELECT AVG(c2.vl_reembolso)
      FROM eventos.tbl_cancelamento c2
      WHERE c2.vl_reembolso IS NOT NULL
  )
GROUP BY
    ua.tp_perfil,
    pol.pc_reembolso
ORDER BY soma_reembolsos DESC;

-- Q47 | Requisitos: RF10, RF11, RF26.vii | Tabelas: 3 | Recursos: SUB-CONSULTA, JOIN, GROUP BY, COUNT
-- Justificativa: Identifica tipos de eventos e atividades com ocupacao de vagas acima da media geral do seu proprio tipo de atividade.
SELECT
    ev.tp_evento,
    at.tp_atividade,
    COUNT(at.cp_id_atividade) AS qtd_atividades_alta_demanda,
    AVG(at.nr_vagas_ocupadas) AS media_ocupadas
FROM eventos.tbl_evento ev
JOIN eventos.tbl_edicao_evento ed ON ed.ce_evento = ev.cp_id_evento
JOIN eventos.tbl_atividade at ON at.ce_edicao = ed.cp_id_edicao
WHERE at.nr_vagas_ocupadas > (
      SELECT AVG(at_sub.nr_vagas_ocupadas)
      FROM eventos.tbl_atividade at_sub
      WHERE at_sub.tp_atividade = at.tp_atividade
  )
GROUP BY
    ev.tp_evento,
    at.tp_atividade
ORDER BY qtd_atividades_alta_demanda DESC;

-- Q48 | Requisitos: RF5, RF6, RF7, RF27 | Tabelas: 5 | Recursos: SUB-CONSULTA, JOIN, GROUP BY, COUNT
-- Justificativa: Apura a receita de inscricoes em modalidades COMBO (nova associacao ou renovacao) por categoria e faixa de lote.
SELECT
    cat.nm_categoria,
    f.nm_faixa,
    COUNT(i.cp_id_inscricao) AS total_inscritos_combo,
    SUM(pr.vl_inscricao) AS receita_evento,
    SUM(pr.vl_associacao) AS receita_associacao_sbtc
FROM eventos.tbl_preco_inscricao pr
JOIN eventos.tbl_categoria_inscricao cat ON cat.cp_id_categoria = pr.ce_categoria
JOIN eventos.tbl_faixa_inscricao f ON f.cp_id_faixa = pr.ce_faixa
JOIN eventos.tbl_inscricao i ON i.ce_preco = pr.cp_id_preco
WHERE pr.ce_modalidade IN (
      SELECT m.cp_id_modalidade
      FROM eventos.tbl_modalidade_inscricao m
      WHERE m.tp_associacao IN ('NOVA', 'RENOVACAO')
  )
GROUP BY
    cat.nm_categoria,
    f.nm_faixa
ORDER BY total_inscritos_combo DESC;

-- Q49 | Requisitos: RF25, RE4, RF30 | Tabelas: 4 | Recursos: SUB-CONSULTA, JOIN, GROUP BY, COUNT
-- Justificativa: Correlaciona registros de auditoria executados por usuarios administrativos que tambem atuaram como analistas de documentos.
SELECT
    ua.nm_login,
    ua.tp_perfil,
    aud.nm_campo_alterado,
    COUNT(aud.cp_id_auditoria) AS registros_auditados
FROM eventos.tbl_auditoria aud
JOIN eventos.tbl_usuario_admin ua ON ua.cp_id_usuario = aud.ce_usuario
JOIN eventos.tbl_pessoa p ON p.cp_id_pessoa = ua.ce_pessoa
WHERE EXISTS (
      SELECT 1
      FROM eventos.tbl_documento_comprovacao doc
      WHERE doc.ce_usuario_analise = ua.cp_id_usuario
  )
GROUP BY
    ua.nm_login,
    ua.tp_perfil,
    aud.nm_campo_alterado
ORDER BY registros_auditados DESC;

-- Q50 | Requisitos: RF14, RF16, RE1 | Tabelas: 5 | Recursos: SUB-CONSULTA, JOIN, GROUP BY, COUNT
-- Justificativa: Soma pagamentos institucionais confirmados provenientes de instituicoes que tambem patrocinam edicoes de eventos.
SELECT
    inst.uf_instituicao,
    inst.tp_instituicao,
    p.tp_pagamento,
    COUNT(pi.ce_pagamento) AS qtd_pagamentos_inst,
    SUM(p.vl_pagamento) AS total_pago_instituicao
FROM eventos.tbl_instituicao inst
JOIN eventos.tbl_pagamento_institucional pi ON pi.ce_instituicao = inst.cp_id_instituicao
JOIN eventos.tbl_pagamento p ON p.cp_id_pagamento = pi.ce_pagamento
JOIN eventos.tbl_inscricao i ON i.cp_id_inscricao = p.ce_inscricao
WHERE p.status_pagamento = 'CONFIRMADO'
  AND EXISTS (
      SELECT 1
      FROM eventos.tbl_patrocinio pat
      WHERE pat.ce_instituicao = inst.cp_id_instituicao
  )
GROUP BY
    inst.uf_instituicao,
    inst.tp_instituicao,
    p.tp_pagamento
ORDER BY total_pago_instituicao DESC;
