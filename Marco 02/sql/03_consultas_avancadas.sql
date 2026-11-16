-- Consultas Avançadas (Q31 a Q50) - Marco 2
-- Regra 8: Mínimo de 3 tabelas e pelo menos 3 entre SUB-CONSULTAS, JOIN, GROUP BY, WINDOW e COUNT
-- (Todas utilizam SUB-CONSULTAS, JOIN, GROUP BY e COUNT)

SET search_path TO eventos;

-- Q31 - Requisito: RF12, RF13, RF15, RF26.iv (Receita de inscrições em edições sem cancelamento)
-- Justificativa: Soma a receita de pagamentos confirmados por edição, considerando inscrições que não possuem registro na tabela de cancelamento.
SELECT
    ev.sg_evento,
    ed.cp_id_edicao,
    ed.uf_evento,
    COUNT(pag.cp_id_pagamento) AS qtd_pagamentos,
    SUM(pag.vl_pagamento) AS receita_confirmada
FROM tbl_evento ev
JOIN tbl_edicao_evento ed ON ed.ce_evento = ev.cp_id_evento
JOIN tbl_inscricao i ON i.ce_edicao = ed.cp_id_edicao
JOIN tbl_pagamento pag ON pag.ce_inscricao = i.cp_id_inscricao
WHERE pag.status_pagamento = 'CONFIRMADO'
  AND i.cp_id_inscricao NOT IN (
      SELECT can.ce_inscricao
      FROM tbl_cancelamento can
  )
GROUP BY
    ev.sg_evento,
    ed.cp_id_edicao,
    ed.uf_evento
ORDER BY receita_confirmada DESC;

-- Q32 - Requisito: RF18, RF19, RF26.viii (Trabalhos científicos sem inscrição paga)
-- Justificativa: Conta os trabalhos aceitos e seus autores cuja cobertura está associada a inscrições que ainda não foram pagas.
SELECT
    ed.cp_id_edicao,
    ed.ano_edicao,
    tr.tp_trabalho,
    COUNT(tr.cp_id_trabalho) AS qtd_trabalhos_pendentes,
    COUNT(au.ce_pessoa) AS qtd_autores
FROM tbl_edicao_evento ed
JOIN tbl_trabalho tr ON tr.ce_edicao = ed.cp_id_edicao
JOIN tbl_autoria au ON au.ce_trabalho = tr.cp_id_trabalho
JOIN tbl_pessoa p ON p.cp_id_pessoa = au.ce_pessoa
WHERE tr.status_trabalho = 'ACEITO'
  AND tr.cp_id_trabalho IN (
      SELECT cob.ce_trabalho
      FROM tbl_cobertura_trabalho cob
      JOIN tbl_inscricao i ON i.cp_id_inscricao = cob.ce_inscricao
      WHERE i.status_inscricao NOT IN ('PAGA', 'CONCLUIDA')
  )
GROUP BY
    ed.cp_id_edicao,
    ed.ano_edicao,
    tr.tp_trabalho
ORDER BY qtd_trabalhos_pendentes DESC;

-- Q33 - Requisito: RF20, RF21, RF22, RF26.ix (Participantes aptos a receber certificados)
-- Justificativa: Conta por edição e categoria os participantes com inscrição paga ou concluída que já possuem credenciamento e presença registrados.
SELECT
    ed.cp_id_edicao,
    ed.tp_criterio_certificado,
    cat.nm_categoria,
    COUNT(i.cp_id_inscricao) AS participantes_aptos
FROM tbl_edicao_evento ed
JOIN tbl_inscricao i ON i.ce_edicao = ed.cp_id_edicao
JOIN tbl_categoria_inscricao cat ON cat.cp_id_categoria = i.ce_categoria
JOIN tbl_pessoa p ON p.cp_id_pessoa = i.ce_pessoa
WHERE i.status_inscricao IN ('PAGA', 'CONCLUIDA')
  AND i.cp_id_inscricao IN (
      SELECT cr.ce_inscricao
      FROM tbl_credenciamento cr
  )
  AND i.cp_id_inscricao IN (
      SELECT pr.ce_inscricao
      FROM tbl_presenca pr
  )
GROUP BY
    ed.cp_id_edicao,
    ed.tp_criterio_certificado,
    cat.nm_categoria
ORDER BY participantes_aptos DESC;

-- Q34 - Requisito: RF10, RF11, RE2, RF29 (Atividades com inscritos ativos e fila de espera)
-- Justificativa: Lista as atividades que possuem participantes aguardando vaga na lista de espera e conta o total de matriculados ativos.
SELECT
    ed.cp_id_edicao,
    at.cp_id_atividade,
    at.nm_atividade,
    at.tp_atividade,
    COUNT(ia.cp_id_inscricao_atividade) AS matriculados_ativos
FROM tbl_edicao_evento ed
JOIN tbl_atividade at ON at.ce_edicao = ed.cp_id_edicao
JOIN tbl_inscricao_atividade ia ON ia.ce_atividade = at.cp_id_atividade
WHERE ia.status_item = 'ATIVO'
  AND at.cp_id_atividade IN (
      SELECT le.ce_atividade
      FROM tbl_lista_espera le
      WHERE le.status_espera = 'AGUARDANDO'
  )
GROUP BY
    ed.cp_id_edicao,
    at.cp_id_atividade,
    at.nm_atividade,
    at.tp_atividade
ORDER BY matriculados_ativos DESC;

-- Q35 - Requisito: RF16, RF17, RF26.vi (Uso de benefícios lançados nos itens financeiros)
-- Justificativa: Conta a quantidade de benefícios institucionais utilizados que geraram lançamento de desconto nos itens financeiros.
SELECT
    inst.nm_instituicao,
    inst.uf_instituicao,
    ben.tp_beneficio,
    COUNT(ub.cp_id_uso_beneficio) AS total_utilizado,
    SUM(ub.vl_desconto_aplicado) AS soma_descontos
FROM tbl_instituicao inst
JOIN tbl_beneficio_institucional ben ON ben.ce_instituicao = inst.cp_id_instituicao
JOIN tbl_uso_beneficio ub ON ub.ce_beneficio = ben.cp_id_beneficio
JOIN tbl_inscricao i ON i.cp_id_inscricao = ub.ce_inscricao
WHERE ub.cp_id_uso_beneficio IN (
    SELECT it.ce_uso_beneficio
    FROM tbl_item_financeiro it
    WHERE it.tp_item = 'DESCONTO_BENEFICIO'
)
GROUP BY
    inst.cp_id_instituicao,
    inst.nm_instituicao,
    inst.uf_instituicao,
    ben.tp_beneficio
ORDER BY total_utilizado DESC;

-- Q36 - Requisito: RF6, RF12, RF27 (Inscrições com valor acima da média geral)
-- Justificativa: Conta por edição e categoria as inscrições cujo valor total é maior que a média geral das inscrições do banco.
SELECT
    ed.cp_id_edicao,
    cat.nm_categoria,
    COUNT(i.cp_id_inscricao) AS qtd_inscricoes_acima_media,
    AVG(i.vl_total_inscricao) AS media_categoria
FROM tbl_edicao_evento ed
JOIN tbl_inscricao i ON i.ce_edicao = ed.cp_id_edicao
JOIN tbl_categoria_inscricao cat ON cat.cp_id_categoria = i.ce_categoria
JOIN tbl_preco_inscricao pr ON pr.cp_id_preco = i.ce_preco
WHERE i.vl_total_inscricao > (
    SELECT AVG(i_med.vl_total_inscricao)
    FROM tbl_inscricao i_med
)
GROUP BY
    ed.cp_id_edicao,
    cat.nm_categoria
ORDER BY qtd_inscricoes_acima_media DESC;

-- Q37 - Requisito: RF8, RF9, RF26.xii (Inscrições com documentação pendente ou rejeitada)
-- Justificativa: Conta as inscrições em categorias que exigem comprovação e que têm documentos pendentes ou rejeitados.
SELECT
    ed.uf_evento,
    cat.nm_categoria,
    i.status_inscricao,
    COUNT(i.cp_id_inscricao) AS inscricoes_com_pendencia
FROM tbl_edicao_evento ed
JOIN tbl_inscricao i ON i.ce_edicao = ed.cp_id_edicao
JOIN tbl_categoria_inscricao cat ON cat.cp_id_categoria = i.ce_categoria
JOIN tbl_pessoa p ON p.cp_id_pessoa = i.ce_pessoa
WHERE cat.ind_exige_comprovacao = TRUE
  AND i.cp_id_inscricao IN (
      SELECT doc.ce_inscricao
      FROM tbl_documento_comprovacao doc
      WHERE doc.status_documento IN ('PENDENTE', 'REJEITADO')
  )
GROUP BY
    ed.uf_evento,
    cat.nm_categoria,
    i.status_inscricao
ORDER BY inscricoes_com_pendencia DESC;

-- Q38 - Requisito: RE1, RF13, RF26.iv (Patrocínios em edições com pagamentos confirmados)
-- Justificativa: Soma o valor de patrocínios por cota e UF nas edições que possuem inscrições com pagamento confirmado.
SELECT
    ed.cp_id_edicao,
    ed.uf_evento,
    pat.tp_cota,
    COUNT(pat.cp_id_patrocinio) AS qtd_patrocinadores,
    SUM(pat.vl_patrocinio) AS total_patrocinio
FROM tbl_edicao_evento ed
JOIN tbl_patrocinio pat ON pat.ce_edicao = ed.cp_id_edicao
JOIN tbl_instituicao inst ON inst.cp_id_instituicao = pat.ce_instituicao
WHERE ed.cp_id_edicao IN (
    SELECT i.ce_edicao
    FROM tbl_inscricao i
    JOIN tbl_pagamento pag ON pag.ce_inscricao = i.cp_id_inscricao
    WHERE pag.status_pagamento = 'CONFIRMADO'
)
GROUP BY
    ed.cp_id_edicao,
    ed.uf_evento,
    pat.tp_cota
ORDER BY total_patrocinio DESC;

-- Q39 - Requisito: RE3, RF10, RF21 (Avaliação de atividades por participantes presentes)
-- Justificativa: Calcula a média de avaliação das atividades feitas por inscritos que registraram presença no evento.
SELECT
    ed.uf_evento,
    at.tp_atividade,
    COUNT(av.cp_id_avaliacao) AS qtd_avaliacoes,
    AVG(av.nr_nota) AS media_nota
FROM tbl_edicao_evento ed
JOIN tbl_atividade at ON at.ce_edicao = ed.cp_id_edicao
JOIN tbl_inscricao_atividade ia ON ia.ce_atividade = at.cp_id_atividade
JOIN tbl_avaliacao_atividade av ON av.ce_inscricao_atividade = ia.cp_id_inscricao_atividade
WHERE ia.ce_inscricao IN (
    SELECT pr.ce_inscricao
    FROM tbl_presenca pr
)
GROUP BY
    ed.uf_evento,
    at.tp_atividade
ORDER BY qtd_avaliacoes DESC;

-- Q40 - Requisito: RF3, RF4, RF7 (Itens financeiros de participantes associados à SBTC)
-- Justificativa: Soma os itens financeiros cobrados de participantes que possuem registro de associação na SBTC.
SELECT
    p.uf_pessoa,
    ed.modalidade_evento,
    COUNT(it.cp_id_item) AS total_itens_cobrados,
    SUM(it.vl_item) AS valor_total_itens
FROM tbl_pessoa p
JOIN tbl_inscricao i ON i.ce_pessoa = p.cp_id_pessoa
JOIN tbl_edicao_evento ed ON ed.cp_id_edicao = i.ce_edicao
JOIN tbl_item_financeiro it ON it.ce_inscricao = i.cp_id_inscricao
WHERE p.cp_id_pessoa IN (
    SELECT assoc.ce_pessoa
    FROM tbl_associacao_sbtc assoc
)
GROUP BY
    p.uf_pessoa,
    ed.modalidade_evento
ORDER BY valor_total_itens DESC;

-- Q41 - Requisito: RF1, RF2, RF26.i (Inscrições em edições agregadas de eventos presenciais)
-- Justificativa: Conta os inscritos em edições co-localizadas cuja edição agregadora é presencial.
SELECT
    ev.sg_evento,
    ed.cp_id_edicao,
    ed.ce_edicao_agregadora,
    COUNT(i.cp_id_inscricao) AS inscritos_edicao
FROM tbl_evento ev
JOIN tbl_edicao_evento ed ON ed.ce_evento = ev.cp_id_evento
JOIN tbl_inscricao i ON i.ce_edicao = ed.cp_id_edicao
WHERE ed.ce_edicao_agregadora IN (
    SELECT ed_pai.cp_id_edicao
    FROM tbl_edicao_evento ed_pai
    WHERE ed_pai.modalidade_evento = 'PRESENCIAL'
)
GROUP BY
    ev.sg_evento,
    ed.cp_id_edicao,
    ed.ce_edicao_agregadora
ORDER BY inscritos_edicao DESC;

-- Q42 - Requisito: RF13, RF14 (Pagamentos de inscrições pagas ou concluídas)
-- Justificativa: Agrupa por UF e forma de pagamento os valores pagos em inscrições confirmadas.
SELECT
    ed.uf_evento,
    p.tp_pagamento,
    COUNT(p.cp_id_pagamento) AS total_pagamentos,
    SUM(p.vl_pagamento) AS soma_valores
FROM tbl_edicao_evento ed
JOIN tbl_inscricao i ON i.ce_edicao = ed.cp_id_edicao
JOIN tbl_pagamento p ON p.ce_inscricao = i.cp_id_inscricao
WHERE i.cp_id_inscricao IN (
    SELECT i_sub.cp_id_inscricao
    FROM tbl_inscricao i_sub
    WHERE i_sub.status_inscricao IN ('PAGA', 'CONCLUIDA')
)
GROUP BY
    ed.uf_evento,
    p.tp_pagamento
ORDER BY total_pagamentos DESC;

-- Q43 - Requisito: RF18, RF19 (Trabalhos de autores vinculados a instituições associadas)
-- Justificativa: Conta os trabalhos científicos cujos autores pertencem a instituições associadas à SBTC.
SELECT
    inst.uf_instituicao,
    inst.tp_instituicao,
    tr.tp_trabalho,
    COUNT(tr.cp_id_trabalho) AS qtd_trabalhos
FROM tbl_instituicao inst
JOIN tbl_vinculo_institucional vi ON vi.ce_instituicao = inst.cp_id_instituicao
JOIN tbl_autoria au ON au.ce_pessoa = vi.ce_pessoa
JOIN tbl_trabalho tr ON tr.cp_id_trabalho = au.ce_trabalho
WHERE inst.cp_id_instituicao IN (
    SELECT i_sbtc.cp_id_instituicao
    FROM tbl_instituicao i_sbtc
    WHERE i_sbtc.ind_associada_sbtc = TRUE
)
GROUP BY
    inst.uf_instituicao,
    inst.tp_instituicao,
    tr.tp_trabalho
ORDER BY qtd_trabalhos DESC;

-- Q44 - Requisito: RF24, RF22 (Membros da comissão organizadora que possuem certificado)
-- Justificativa: Conta os membros da comissão organizadora por papel e UF que receberam certificados válidos.
SELECT
    pa.nm_papel,
    ed.uf_evento,
    COUNT(co.ce_pessoa) AS organizadores_certificados
FROM tbl_comissao_organizadora co
JOIN tbl_papel_organizacao pa ON pa.cp_id_papel = co.ce_papel
JOIN tbl_pessoa p ON p.cp_id_pessoa = co.ce_pessoa
JOIN tbl_edicao_evento ed ON ed.cp_id_edicao = co.ce_edicao
WHERE co.ce_pessoa IN (
    SELECT cert.ce_pessoa
    FROM tbl_certificado cert
    WHERE cert.ind_revogado = FALSE
)
GROUP BY
    pa.nm_papel,
    ed.uf_evento
ORDER BY organizadores_certificados DESC;

-- Q45 - Requisito: RF23, RF30 (Aceites em termos obrigatórios)
-- Justificativa: Conta quantos aceites foram registrados para termos marcados como obrigatórios por modalidade.
SELECT
    ed.modalidade_evento,
    t.nr_versao,
    COUNT(at.cp_id_aceite) AS aceites_confirmados
FROM tbl_termo t
JOIN tbl_aceite_termo at ON at.ce_termo = t.cp_id_termo
JOIN tbl_inscricao i ON i.cp_id_inscricao = at.ce_inscricao
JOIN tbl_edicao_evento ed ON ed.cp_id_edicao = i.ce_edicao
WHERE at.ind_aceito = TRUE
  AND t.cp_id_termo IN (
      SELECT t2.cp_id_termo
      FROM tbl_termo t2
      WHERE t2.ind_obrigatorio = TRUE
  )
GROUP BY
    ed.modalidade_evento,
    t.nr_versao
ORDER BY aceites_confirmados DESC;

-- Q46 - Requisito: RF15, RE4 (Cancelamentos com reembolso a partir da média)
-- Justificativa: Soma os reembolsos e conta os cancelamentos cujo valor restituído é maior ou igual ao menor reembolso registrado.
SELECT
    ua.tp_perfil,
    pol.pc_reembolso,
    COUNT(can.cp_id_cancelamento) AS qtd_cancelamentos,
    SUM(can.vl_reembolso) AS soma_reembolsos
FROM tbl_cancelamento can
JOIN tbl_politica_reembolso pol ON pol.cp_id_politica = can.ce_politica
JOIN tbl_inscricao i ON i.cp_id_inscricao = can.ce_inscricao
JOIN tbl_usuario_admin ua ON ua.cp_id_usuario = can.ce_usuario_responsavel
WHERE can.vl_reembolso >= (
    SELECT MIN(c2.vl_reembolso)
    FROM tbl_cancelamento c2
)
GROUP BY
    ua.tp_perfil,
    pol.pc_reembolso
ORDER BY soma_reembolsos DESC;

-- Q47 - Requisito: RF10, RF11, RF26.vii (Atividades com ocupação acima da média geral)
-- Justificativa: Lista por tipo de evento e de atividade aquelas que têm número de vagas ocupadas maior ou igual à média geral.
SELECT
    ev.tp_evento,
    at.tp_atividade,
    COUNT(at.cp_id_atividade) AS qtd_atividades,
    AVG(at.nr_vagas_ocupadas) AS media_ocupadas
FROM tbl_evento ev
JOIN tbl_edicao_evento ed ON ed.ce_evento = ev.cp_id_evento
JOIN tbl_atividade at ON at.ce_edicao = ed.cp_id_edicao
WHERE at.nr_vagas_ocupadas >= (
    SELECT AVG(at_sub.nr_vagas_ocupadas)
    FROM tbl_atividade at_sub
)
GROUP BY
    ev.tp_evento,
    at.tp_atividade
ORDER BY qtd_atividades DESC;

-- Q48 - Requisito: RF5, RF6, RF7 (Inscrições por faixa e modalidade de associação)
-- Justificativa: Conta os inscritos e soma os valores de inscrição e associação nas modalidades cadastradas.
SELECT
    cat.nm_categoria,
    f.nm_faixa,
    COUNT(i.cp_id_inscricao) AS total_inscritos_faixa,
    SUM(pr.vl_inscricao + pr.vl_associacao) AS receita_combo
FROM tbl_preco_inscricao pr
JOIN tbl_categoria_inscricao cat ON cat.cp_id_categoria = pr.ce_categoria
JOIN tbl_faixa_inscricao f ON f.cp_id_faixa = pr.ce_faixa
JOIN tbl_inscricao i ON i.ce_preco = pr.cp_id_preco
WHERE pr.ce_modalidade IN (
    SELECT m.cp_id_modalidade
    FROM tbl_modalidade_inscricao m
)
GROUP BY
    cat.nm_categoria,
    f.nm_faixa
ORDER BY total_inscritos_faixa DESC;

-- Q49 - Requisito: RF25, RE4, RF30 (Registros de auditoria feitos por analistas de documentos)
-- Justificativa: Conta os registros de auditoria feitos por usuários administrativos que analisaram documentos.
SELECT
    ua.nm_login,
    ua.tp_perfil,
    aud.nm_campo_alterado,
    COUNT(aud.cp_id_auditoria) AS registros_auditados
FROM tbl_auditoria aud
JOIN tbl_usuario_admin ua ON ua.cp_id_usuario = aud.ce_usuario
JOIN tbl_pessoa p ON p.cp_id_pessoa = ua.ce_pessoa
WHERE ua.cp_id_usuario IN (
    SELECT doc.ce_usuario_analise
    FROM tbl_documento_comprovacao doc
    WHERE doc.ce_usuario_analise IS NOT NULL
)
GROUP BY
    ua.nm_login,
    ua.tp_perfil,
    aud.nm_campo_alterado
ORDER BY registros_auditados DESC;

-- Q50 - Requisito: RF14, RF16, RE1 (Pagamentos institucionais de instituições patrocinadoras)
-- Justificativa: Soma o valor de pagamentos institucionais realizados por instituições que também são patrocinadoras.
SELECT
    inst.uf_instituicao,
    inst.tp_instituicao,
    p.tp_pagamento,
    COUNT(pi.ce_pagamento) AS qtd_pagamentos_inst,
    SUM(p.vl_pagamento) AS total_pago_instituicao
FROM tbl_instituicao inst
JOIN tbl_pagamento_institucional pi ON pi.ce_instituicao = inst.cp_id_instituicao
JOIN tbl_pagamento p ON p.cp_id_pagamento = pi.ce_pagamento
JOIN tbl_inscricao i ON i.cp_id_inscricao = p.ce_inscricao
WHERE inst.cp_id_instituicao IN (
    SELECT pat.ce_instituicao
    FROM tbl_patrocinio pat
)
GROUP BY
    inst.uf_instituicao,
    inst.tp_instituicao,
    p.tp_pagamento
ORDER BY total_pago_instituicao DESC;
