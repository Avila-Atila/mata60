-- Plano de Otimização 1: Álgebra Relacional (Q01 a Q10 e Q31 a Q40)
-- Técnicas utilizadas:
-- 1. Antecipação de seleção: mover filtros do HAVING para o WHERE antes de agrupar.
-- 2. Projeção / redução no agrupamento: retirar colunas de texto não exibidas do GROUP BY e JOINs desnecessários.
-- 3. Substituição de subconsultas (IN / NOT IN) por JOIN direto.

SET search_path TO eventos;

-- Q01 Otimizada (Intermediária)
-- Técnicas: filtro movido do HAVING para o WHERE + retirada de ds_evento e ds_categoria do GROUP BY
SELECT
    ev.sg_evento,
    ev.nm_evento,
    ed.ano_edicao,
    cat.nm_categoria,
    COUNT(i.cp_id_inscricao) AS total_inscritos,
    AVG(i.vl_total_inscricao) AS media_valor
FROM tbl_edicao_evento ed
JOIN tbl_inscricao i ON i.ce_edicao = ed.cp_id_edicao
JOIN tbl_evento ev ON ev.cp_id_evento = ed.ce_evento
JOIN tbl_categoria_inscricao cat ON cat.cp_id_categoria = i.ce_categoria
WHERE ed.modalidade_evento = 'PRESENCIAL'
  AND ed.uf_evento = 'BA'
GROUP BY
    ev.cp_id_evento,
    ev.sg_evento,
    ev.nm_evento,
    ed.ano_edicao,
    cat.nm_categoria
ORDER BY total_inscritos DESC;

-- Q02 Otimizada (Intermediária)
-- Técnicas: filtro movido do HAVING para o WHERE + retirada de cidade_evento e ds_categoria do GROUP BY
SELECT
    ed.cp_id_edicao,
    cat.nm_categoria,
    pag.tp_pagamento,
    COUNT(pag.cp_id_pagamento) AS qtd_pagamentos,
    SUM(pag.vl_pagamento) AS receita_confirmada
FROM tbl_pagamento pag
JOIN tbl_inscricao i ON i.cp_id_inscricao = pag.ce_inscricao
JOIN tbl_edicao_evento ed ON ed.cp_id_edicao = i.ce_edicao
JOIN tbl_categoria_inscricao cat ON cat.cp_id_categoria = i.ce_categoria
WHERE pag.status_pagamento = 'CONFIRMADO'
  AND pag.tp_pagamento = 'BOLETO'
GROUP BY
    ed.cp_id_edicao,
    cat.nm_categoria,
    pag.tp_pagamento
ORDER BY receita_confirmada DESC;

-- Q03 Otimizada (Intermediária)
-- Técnicas: filtro movido do HAVING para o WHERE + retirada de ds_categoria do GROUP BY
SELECT
    ed.cp_id_edicao,
    ed.cidade_evento,
    cat.nm_categoria,
    doc.tp_documento,
    COUNT(doc.cp_id_documento) AS total_pendentes
FROM tbl_documento_comprovacao doc
JOIN tbl_inscricao i ON i.cp_id_inscricao = doc.ce_inscricao
JOIN tbl_edicao_evento ed ON ed.cp_id_edicao = i.ce_edicao
JOIN tbl_categoria_inscricao cat ON cat.cp_id_categoria = i.ce_categoria
WHERE doc.status_documento = 'PENDENTE'
  AND ed.uf_evento = 'SP'
GROUP BY
    ed.cp_id_edicao,
    ed.cidade_evento,
    cat.nm_categoria,
    doc.tp_documento
ORDER BY total_pendentes DESC;

-- Q04 Otimizada (Intermediária)
-- Técnicas: filtro movido do HAVING para o WHERE + retirada de cidade_evento do GROUP BY
SELECT
    ed.cp_id_edicao,
    at.nm_atividade,
    at.tp_atividade,
    at.nr_capacidade,
    COUNT(ia.cp_id_inscricao_atividade) AS inscritos_ativos,
    SUM(ia.vl_cobrado) AS receita_atividade
FROM tbl_atividade at
JOIN tbl_inscricao_atividade ia ON ia.ce_atividade = at.cp_id_atividade
JOIN tbl_inscricao i ON i.cp_id_inscricao = ia.ce_inscricao
JOIN tbl_edicao_evento ed ON ed.cp_id_edicao = at.ce_edicao
WHERE at.ind_inscricao_adicional = TRUE
  AND ia.status_item = 'ATIVO'
  AND at.tp_atividade = 'MINICURSO'
GROUP BY
    ed.cp_id_edicao,
    at.cp_id_atividade,
    at.nm_atividade,
    at.tp_atividade,
    at.nr_capacidade
ORDER BY inscritos_ativos DESC;

-- Q05 Otimizada (Intermediária)
-- Técnicas: filtro movido do HAVING para o WHERE + retirada de nm_instituicao do GROUP BY
SELECT
    inst.uf_instituicao,
    inst.sg_instituicao,
    inst.tp_instituicao,
    COUNT(i.cp_id_inscricao) AS total_inscricoes
FROM tbl_instituicao inst
JOIN tbl_vinculo_institucional vi ON vi.ce_instituicao = inst.cp_id_instituicao
JOIN tbl_pessoa p ON p.cp_id_pessoa = vi.ce_pessoa
JOIN tbl_inscricao i ON i.ce_pessoa = p.cp_id_pessoa
WHERE i.status_inscricao = 'CONCLUIDA'
  AND inst.uf_instituicao = 'BA'
GROUP BY
    inst.cp_id_instituicao,
    inst.uf_instituicao,
    inst.sg_instituicao,
    inst.tp_instituicao
ORDER BY total_inscricoes DESC;

-- Q06 Otimizada (Intermediária)
-- Técnicas: filtro movido do HAVING para o WHERE + retirada de nm_evento e ds_evento do GROUP BY
SELECT
    ev.sg_evento,
    ed.cp_id_edicao,
    it.tp_item,
    COUNT(it.cp_id_item) AS qtd_lancamentos,
    SUM(it.vl_item) AS valor_total_item
FROM tbl_item_financeiro it
JOIN tbl_inscricao i ON i.cp_id_inscricao = it.ce_inscricao
JOIN tbl_edicao_evento ed ON ed.cp_id_edicao = i.ce_edicao
JOIN tbl_evento ev ON ev.cp_id_evento = ed.ce_evento
WHERE it.ind_estornado = FALSE
  AND it.tp_item = 'TAXA_PUBLICACAO'
GROUP BY
    ev.sg_evento,
    ed.cp_id_edicao,
    it.tp_item
ORDER BY valor_total_item DESC;

-- Q07 Otimizada (Intermediária)
-- Técnicas: filtro movido do HAVING para o WHERE + retirada de cidade_evento do GROUP BY
SELECT
    ed.cp_id_edicao,
    tr.tp_trabalho,
    tr.status_trabalho,
    COUNT(au.ce_pessoa) AS total_autores_vinculados
FROM tbl_trabalho tr
JOIN tbl_cobertura_trabalho cob ON cob.ce_trabalho = tr.cp_id_trabalho
JOIN tbl_autoria au ON au.ce_trabalho = tr.cp_id_trabalho
JOIN tbl_edicao_evento ed ON ed.cp_id_edicao = tr.ce_edicao
WHERE cob.status_cobertura = 'ATIVA'
  AND tr.status_trabalho = 'PUBLICADO'
  AND tr.tp_trabalho = 'ARTIGO_COMPLETO'
GROUP BY
    ed.cp_id_edicao,
    tr.tp_trabalho,
    tr.status_trabalho
ORDER BY total_autores_vinculados DESC;

-- Q08 Otimizada (Intermediária)
-- Técnicas: filtro movido do HAVING para o WHERE + retirada de cidade_evento do GROUP BY
SELECT
    ed.cp_id_edicao,
    ed.uf_evento,
    pr.tp_origem_registro,
    COUNT(pr.cp_id_presenca) AS total_presencas
FROM tbl_edicao_evento ed
JOIN tbl_inscricao i ON i.ce_edicao = ed.cp_id_edicao
JOIN tbl_credenciamento cr ON cr.ce_inscricao = i.cp_id_inscricao
JOIN tbl_presenca pr ON pr.ce_inscricao = i.cp_id_inscricao
WHERE ed.uf_evento = 'RJ'
GROUP BY
    ed.cp_id_edicao,
    ed.uf_evento,
    pr.tp_origem_registro
ORDER BY total_presencas DESC;

-- Q09 Otimizada (Intermediária)
-- Técnicas: filtro movido do HAVING para o WHERE + retirada de sg_instituicao do GROUP BY
SELECT
    inst.nm_instituicao,
    inst.uf_instituicao,
    ben.tp_beneficio,
    COUNT(ub.cp_id_uso_beneficio) AS qtd_beneficios_usados,
    SUM(ub.vl_desconto_aplicado) AS total_desconto
FROM tbl_instituicao inst
JOIN tbl_beneficio_institucional ben ON ben.ce_instituicao = inst.cp_id_instituicao
JOIN tbl_uso_beneficio ub ON ub.ce_beneficio = ben.cp_id_beneficio
JOIN tbl_inscricao i ON i.cp_id_inscricao = ub.ce_inscricao
WHERE inst.ind_associada_sbtc = TRUE
  AND inst.uf_instituicao = 'MG'
GROUP BY
    inst.cp_id_instituicao,
    inst.nm_instituicao,
    inst.uf_instituicao,
    ben.tp_beneficio
ORDER BY qtd_beneficios_usados DESC;

-- Q10 Otimizada (Intermediária)
-- Técnicas: filtro movido do HAVING para o WHERE + início do JOIN pela tabela menor (tbl_usuario_admin)
SELECT
    ua.tp_perfil,
    ua.nm_login,
    hist.status_novo,
    COUNT(hist.cp_id_historico) AS total_alteracoes
FROM tbl_usuario_admin ua
JOIN tbl_historico_status_inscricao hist ON hist.ce_usuario_responsavel = ua.cp_id_usuario
JOIN tbl_inscricao i ON i.cp_id_inscricao = hist.ce_inscricao
JOIN tbl_edicao_evento ed ON ed.cp_id_edicao = i.ce_edicao
WHERE ua.ind_ativo = TRUE
  AND ua.tp_perfil = 'FINANCEIRO'
  AND hist.status_novo = 'PAGA'
GROUP BY
    ua.cp_id_usuario,
    ua.tp_perfil,
    ua.nm_login,
    hist.status_novo
ORDER BY total_alteracoes DESC;

-- Q31 Otimizada (Avançada)
-- Técnicas: substituição do NOT IN por LEFT JOIN com checagem de NULL (anti-join)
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
LEFT JOIN tbl_cancelamento can ON can.ce_inscricao = i.cp_id_inscricao
WHERE pag.status_pagamento = 'CONFIRMADO'
  AND can.cp_id_cancelamento IS NULL
GROUP BY
    ev.sg_evento,
    ed.cp_id_edicao,
    ed.uf_evento
ORDER BY receita_confirmada DESC;

-- Q32 Otimizada (Avançada)
-- Técnicas: substituição da subconsulta IN por JOIN direto e remoção do JOIN desnecessário com tbl_pessoa
SELECT
    ed.cp_id_edicao,
    ed.ano_edicao,
    tr.tp_trabalho,
    COUNT(tr.cp_id_trabalho) AS qtd_trabalhos_pendentes,
    COUNT(au.ce_pessoa) AS qtd_autores
FROM tbl_cobertura_trabalho cob
JOIN tbl_inscricao i ON i.cp_id_inscricao = cob.ce_inscricao
JOIN tbl_trabalho tr ON tr.cp_id_trabalho = cob.ce_trabalho
JOIN tbl_edicao_evento ed ON ed.cp_id_edicao = tr.ce_edicao
JOIN tbl_autoria au ON au.ce_trabalho = tr.cp_id_trabalho
WHERE tr.status_trabalho = 'ACEITO'
  AND i.status_inscricao NOT IN ('PAGA', 'CONCLUIDA')
GROUP BY
    ed.cp_id_edicao,
    ed.ano_edicao,
    tr.tp_trabalho
ORDER BY qtd_trabalhos_pendentes DESC;

-- Q33 Otimizada (Avançada)
-- Técnicas: substituição das subconsultas IN por JOIN e remoção do JOIN desnecessário com tbl_pessoa
SELECT
    ed.cp_id_edicao,
    ed.tp_criterio_certificado,
    cat.nm_categoria,
    COUNT(DISTINCT i.cp_id_inscricao) AS participantes_aptos
FROM tbl_inscricao i
JOIN tbl_credenciamento cr ON cr.ce_inscricao = i.cp_id_inscricao
JOIN tbl_presenca pr ON pr.ce_inscricao = i.cp_id_inscricao
JOIN tbl_edicao_evento ed ON ed.cp_id_edicao = i.ce_edicao
JOIN tbl_categoria_inscricao cat ON cat.cp_id_categoria = i.ce_categoria
WHERE i.status_inscricao IN ('PAGA', 'CONCLUIDA')
GROUP BY
    ed.cp_id_edicao,
    ed.tp_criterio_certificado,
    cat.nm_categoria
ORDER BY participantes_aptos DESC;

-- Q34 Otimizada (Avançada)
-- Técnicas: substituição da subconsulta IN em tbl_lista_espera por JOIN com subconsulta filtrada
SELECT
    ed.cp_id_edicao,
    at.cp_id_atividade,
    at.nm_atividade,
    at.tp_atividade,
    COUNT(ia.cp_id_inscricao_atividade) AS matriculados_ativos
FROM (
    SELECT DISTINCT ce_atividade
    FROM tbl_lista_espera
    WHERE status_espera = 'AGUARDANDO'
) le
JOIN tbl_atividade at ON at.cp_id_atividade = le.ce_atividade
JOIN tbl_edicao_evento ed ON ed.cp_id_edicao = at.ce_edicao
JOIN tbl_inscricao_atividade ia ON ia.ce_atividade = at.cp_id_atividade
WHERE ia.status_item = 'ATIVO'
GROUP BY
    ed.cp_id_edicao,
    at.cp_id_atividade,
    at.nm_atividade,
    at.tp_atividade
ORDER BY matriculados_ativos DESC;

-- Q35 Otimizada (Avançada)
-- Técnicas: substituição da subconsulta IN em tbl_item_financeiro por JOIN direto
SELECT
    inst.nm_instituicao,
    inst.uf_instituicao,
    ben.tp_beneficio,
    COUNT(DISTINCT ub.cp_id_uso_beneficio) AS total_utilizado,
    SUM(ub.vl_desconto_aplicado) AS soma_descontos
FROM tbl_item_financeiro it
JOIN tbl_uso_beneficio ub ON ub.cp_id_uso_beneficio = it.ce_uso_beneficio
JOIN tbl_beneficio_institucional ben ON ben.cp_id_beneficio = ub.ce_beneficio
JOIN tbl_instituicao inst ON inst.cp_id_instituicao = ben.ce_instituicao
WHERE it.tp_item = 'DESCONTO_BENEFICIO'
GROUP BY
    inst.cp_id_instituicao,
    inst.nm_instituicao,
    inst.uf_instituicao,
    ben.tp_beneficio
ORDER BY total_utilizado DESC;

-- Q36 Otimizada (Avançada)
-- Técnicas: remoção do JOIN desnecessário com tbl_preco_inscricao (que não era exibido no SELECT)
SELECT
    ed.cp_id_edicao,
    cat.nm_categoria,
    COUNT(i.cp_id_inscricao) AS qtd_inscricoes_acima_media,
    AVG(i.vl_total_inscricao) AS media_categoria
FROM tbl_edicao_evento ed
JOIN tbl_inscricao i ON i.ce_edicao = ed.cp_id_edicao
JOIN tbl_categoria_inscricao cat ON cat.cp_id_categoria = i.ce_categoria
WHERE i.vl_total_inscricao > (
    SELECT AVG(i_med.vl_total_inscricao)
    FROM tbl_inscricao i_med
)
GROUP BY
    ed.cp_id_edicao,
    cat.nm_categoria
ORDER BY qtd_inscricoes_acima_media DESC;

-- Q37 Otimizada (Avançada)
-- Técnicas: substituição da subconsulta IN por JOIN e remoção do JOIN desnecessário com tbl_pessoa
SELECT
    ed.uf_evento,
    cat.nm_categoria,
    i.status_inscricao,
    COUNT(DISTINCT i.cp_id_inscricao) AS inscricoes_com_pendencia
FROM tbl_documento_comprovacao doc
JOIN tbl_inscricao i ON i.cp_id_inscricao = doc.ce_inscricao
JOIN tbl_categoria_inscricao cat ON cat.cp_id_categoria = i.ce_categoria
JOIN tbl_edicao_evento ed ON ed.cp_id_edicao = i.ce_edicao
WHERE cat.ind_exige_comprovacao = TRUE
  AND doc.status_documento IN ('PENDENTE', 'REJEITADO')
GROUP BY
    ed.uf_evento,
    cat.nm_categoria,
    i.status_inscricao
ORDER BY inscricoes_com_pendencia DESC;

-- Q38 Otimizada (Avançada)
-- Técnicas: substituição da subconsulta IN por JOIN com as edições confirmadas
SELECT
    ed.cp_id_edicao,
    ed.uf_evento,
    pat.tp_cota,
    COUNT(pat.cp_id_patrocinio) AS qtd_patrocinadores,
    SUM(pat.vl_patrocinio) AS total_patrocinio
FROM (
    SELECT DISTINCT i.ce_edicao
    FROM tbl_inscricao i
    JOIN tbl_pagamento pag ON pag.ce_inscricao = i.cp_id_inscricao
    WHERE pag.status_pagamento = 'CONFIRMADO'
) ed_conf
JOIN tbl_edicao_evento ed ON ed.cp_id_edicao = ed_conf.ce_edicao
JOIN tbl_patrocinio pat ON pat.ce_edicao = ed.cp_id_edicao
JOIN tbl_instituicao inst ON inst.cp_id_instituicao = pat.ce_instituicao
GROUP BY
    ed.cp_id_edicao,
    ed.uf_evento,
    pat.tp_cota
ORDER BY total_patrocinio DESC;

-- Q39 Otimizada (Avançada)
-- Técnicas: substituição da subconsulta IN em tbl_presenca por JOIN
SELECT
    ed.uf_evento,
    at.tp_atividade,
    COUNT(DISTINCT av.cp_id_avaliacao) AS qtd_avaliacoes,
    AVG(av.nr_nota) AS media_nota
FROM tbl_avaliacao_atividade av
JOIN tbl_inscricao_atividade ia ON ia.cp_id_inscricao_atividade = av.ce_inscricao_atividade
JOIN tbl_presenca pr ON pr.ce_inscricao = ia.ce_inscricao
JOIN tbl_atividade at ON at.cp_id_atividade = ia.ce_atividade
JOIN tbl_edicao_evento ed ON ed.cp_id_edicao = at.ce_edicao
GROUP BY
    ed.uf_evento,
    at.tp_atividade
ORDER BY qtd_avaliacoes DESC;

-- Q40 Otimizada (Avançada)
-- Técnicas: substituição da subconsulta IN em tbl_associacao_sbtc por JOIN direto
SELECT
    p.uf_pessoa,
    ed.modalidade_evento,
    COUNT(it.cp_id_item) AS total_itens_cobrados,
    SUM(it.vl_item) AS valor_total_itens
FROM (
    SELECT DISTINCT ce_pessoa
    FROM tbl_associacao_sbtc
) assoc
JOIN tbl_pessoa p ON p.cp_id_pessoa = assoc.ce_pessoa
JOIN tbl_inscricao i ON i.ce_pessoa = p.cp_id_pessoa
JOIN tbl_edicao_evento ed ON ed.cp_id_edicao = i.ce_edicao
JOIN tbl_item_financeiro it ON it.ce_inscricao = i.cp_id_inscricao
GROUP BY
    p.uf_pessoa,
    ed.modalidade_evento
ORDER BY valor_total_itens DESC;
