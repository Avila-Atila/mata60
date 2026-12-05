-- =============================================================================
-- EventOS (Marco 2 - OCRA) - Consultas Intermediarias (Q01 a Q30)
-- Padrao: ISO/IEC 9075 (SQL ANSI) | Qualificacao explicita do esquema eventos
-- Regra 7: Minimo de 3 tabelas E pelo menos 2 entre JOIN, GROUP BY, WINDOW e COUNT
-- Regra 9: Cada consulta explicitamente associada a requisito(s) com justificativa
-- =============================================================================

-- Q01 | Requisitos: RF1, RF5, RF26.i | Tabelas: 4 | Recursos: JOIN, GROUP BY, COUNT
-- Justificativa: Contabiliza o numero de inscritos concluidos e o ticket medio por evento, ano e categoria em edicoes presenciais na Bahia.
SELECT
    ev.sg_evento,
    ev.nm_evento,
    ed.ano_edicao,
    cat.nm_categoria,
    COUNT(i.cp_id_inscricao) AS total_inscritos,
    AVG(i.vl_total_inscricao) AS media_valor_inscricao
FROM eventos.tbl_evento ev
JOIN eventos.tbl_edicao_evento ed ON ed.ce_evento = ev.cp_id_evento
JOIN eventos.tbl_inscricao i ON i.ce_edicao = ed.cp_id_edicao
JOIN eventos.tbl_categoria_inscricao cat ON cat.cp_id_categoria = i.ce_categoria
WHERE ed.modalidade_evento = 'PRESENCIAL'
  AND ed.uf_evento = 'BA'
  AND i.status_inscricao = 'CONCLUIDA'
GROUP BY
    ev.sg_evento,
    ev.nm_evento,
    ed.ano_edicao,
    cat.nm_categoria
ORDER BY total_inscritos DESC, ev.sg_evento ASC;

-- Q02 | Requisitos: RF13, RF14, RF26.v | Tabelas: 4 | Recursos: JOIN, GROUP BY, COUNT
-- Justificativa: Apura a quantidade de pagamentos confirmados e a receita arrecadada via boleto bancario por edicao e categoria de inscricao.
SELECT
    ed.cp_id_edicao,
    ed.ano_edicao,
    cat.nm_categoria,
    pag.tp_pagamento,
    COUNT(pag.cp_id_pagamento) AS qtd_pagamentos,
    SUM(pag.vl_pagamento) AS receita_confirmada
FROM eventos.tbl_edicao_evento ed
JOIN eventos.tbl_inscricao i ON i.ce_edicao = ed.cp_id_edicao
JOIN eventos.tbl_categoria_inscricao cat ON cat.cp_id_categoria = i.ce_categoria
JOIN eventos.tbl_pagamento pag ON pag.ce_inscricao = i.cp_id_inscricao
WHERE pag.status_pagamento = 'CONFIRMADO'
  AND pag.tp_pagamento = 'BOLETO'
GROUP BY
    ed.cp_id_edicao,
    ed.ano_edicao,
    cat.nm_categoria,
    pag.tp_pagamento
ORDER BY receita_confirmada DESC, ed.cp_id_edicao ASC;

-- Q03 | Requisitos: RF8, RF26.xii | Tabelas: 4 | Recursos: JOIN, GROUP BY, COUNT
-- Justificativa: Lista os documentos comprobatorios pendentes de analise agrupados por edicao, categoria e tipo de documento em edicoes de Sao Paulo.
SELECT
    ed.cp_id_edicao,
    ed.cidade_evento,
    cat.nm_categoria,
    doc.tp_documento,
    COUNT(doc.cp_id_documento) AS total_pendentes
FROM eventos.tbl_edicao_evento ed
JOIN eventos.tbl_inscricao i ON i.ce_edicao = ed.cp_id_edicao
JOIN eventos.tbl_categoria_inscricao cat ON cat.cp_id_categoria = i.ce_categoria
JOIN eventos.tbl_documento_comprovacao doc ON doc.ce_inscricao = i.cp_id_inscricao
WHERE doc.status_documento = 'PENDENTE'
  AND ed.uf_evento = 'SP'
GROUP BY
    ed.cp_id_edicao,
    ed.cidade_evento,
    cat.nm_categoria,
    doc.tp_documento
ORDER BY total_pendentes DESC, ed.cp_id_edicao ASC;

-- Q04 | Requisitos: RF10, RF11, RF26.vii | Tabelas: 4 | Recursos: JOIN, GROUP BY, COUNT
-- Justificativa: Mede a ocupacao ativa e a receita gerada em minicursos adicionais com capacidade limitada por edicao.
SELECT
    ed.cp_id_edicao,
    at.nm_atividade,
    at.tp_atividade,
    at.nr_capacidade,
    COUNT(ia.cp_id_inscricao_atividade) AS inscritos_ativos,
    SUM(ia.vl_cobrado) AS receita_atividade
FROM eventos.tbl_edicao_evento ed
JOIN eventos.tbl_atividade at ON at.ce_edicao = ed.cp_id_edicao
JOIN eventos.tbl_inscricao_atividade ia ON ia.ce_atividade = at.cp_id_atividade
JOIN eventos.tbl_inscricao i ON i.cp_id_inscricao = ia.ce_inscricao
WHERE at.ind_inscricao_adicional = TRUE
  AND at.tp_atividade = 'MINICURSO'
  AND ia.status_item = 'ATIVO'
GROUP BY
    ed.cp_id_edicao,
    at.cp_id_atividade,
    at.nm_atividade,
    at.tp_atividade,
    at.nr_capacidade
ORDER BY inscritos_ativos DESC, ed.cp_id_edicao ASC;

-- Q05 | Requisitos: RF16, RF26.xi | Tabelas: 5 | Recursos: JOIN, GROUP BY, COUNT
-- Justificativa: Apresenta a distribuicao de inscricoes concluidas por instituicao e UF para participantes vinculados a instituicoes da regiao Nordeste.
SELECT
    uf.cp_cd_uf,
    uf.nm_regiao,
    inst.sg_instituicao,
    inst.tp_instituicao,
    COUNT(i.cp_id_inscricao) AS total_inscricoes
FROM eventos.tbl_uf uf
JOIN eventos.tbl_instituicao inst ON inst.uf_instituicao = uf.cp_cd_uf
JOIN eventos.tbl_vinculo_institucional vi ON vi.ce_instituicao = inst.cp_id_instituicao
JOIN eventos.tbl_pessoa p ON p.cp_id_pessoa = vi.ce_pessoa
JOIN eventos.tbl_inscricao i ON i.ce_pessoa = p.cp_id_pessoa
WHERE uf.nm_regiao = 'NORDESTE'
  AND i.status_inscricao = 'CONCLUIDA'
GROUP BY
    uf.cp_cd_uf,
    uf.nm_regiao,
    inst.cp_id_instituicao,
    inst.sg_instituicao,
    inst.tp_instituicao
ORDER BY total_inscricoes DESC, inst.sg_instituicao ASC;

-- Q06 | Requisitos: RF12, RF26.iv | Tabelas: 4 | Recursos: JOIN, GROUP BY, COUNT
-- Justificativa: Consolida os lancamentos e a receita de taxas de publicacao nao estornadas por evento e edicao.
SELECT
    ev.sg_evento,
    ed.cp_id_edicao,
    ed.ano_edicao,
    it.tp_item,
    COUNT(it.cp_id_item) AS qtd_lancamentos,
    SUM(it.vl_item) AS valor_total_publicacao
FROM eventos.tbl_evento ev
JOIN eventos.tbl_edicao_evento ed ON ed.ce_evento = ev.cp_id_evento
JOIN eventos.tbl_inscricao i ON i.ce_edicao = ed.cp_id_edicao
JOIN eventos.tbl_item_financeiro it ON it.ce_inscricao = i.cp_id_inscricao
WHERE it.tp_item = 'TAXA_PUBLICACAO'
  AND it.ind_estornado = FALSE
GROUP BY
    ev.sg_evento,
    ed.cp_id_edicao,
    ed.ano_edicao,
    it.tp_item
ORDER BY valor_total_publicacao DESC, ed.cp_id_edicao ASC;

-- Q07 | Requisitos: RF18, RF19 | Tabelas: 4 | Recursos: JOIN, GROUP BY, COUNT
-- Justificativa: Contabiliza a quantidade de autores vinculados a artigos completos ja publicados com cobertura financeira ativa por edicao.
SELECT
    ed.cp_id_edicao,
    ed.ano_edicao,
    tr.tp_trabalho,
    tr.status_trabalho,
    COUNT(au.ce_pessoa) AS total_autores_cobertos
FROM eventos.tbl_edicao_evento ed
JOIN eventos.tbl_trabalho tr ON tr.ce_edicao = ed.cp_id_edicao
JOIN eventos.tbl_autoria au ON au.ce_trabalho = tr.cp_id_trabalho
JOIN eventos.tbl_cobertura_trabalho cob ON cob.ce_trabalho = tr.cp_id_trabalho
WHERE tr.tp_trabalho = 'ARTIGO_COMPLETO'
  AND tr.status_trabalho = 'PUBLICADO'
  AND cob.status_cobertura = 'ATIVA'
GROUP BY
    ed.cp_id_edicao,
    ed.ano_edicao,
    tr.tp_trabalho,
    tr.status_trabalho
ORDER BY total_autores_cobertos DESC, ed.cp_id_edicao ASC;

-- Q08 | Requisitos: RF20, RF21, RF26.x | Tabelas: 4 | Recursos: JOIN, GROUP BY, COUNT
-- Justificativa: Apura a quantidade de registros de presenca via QRCODE de participantes credenciados nas edicoes do Rio de Janeiro.
SELECT
    ed.cp_id_edicao,
    ed.ano_edicao,
    ed.uf_evento,
    pr.tp_origem_registro,
    COUNT(pr.cp_id_presenca) AS total_presencas
FROM eventos.tbl_edicao_evento ed
JOIN eventos.tbl_inscricao i ON i.ce_edicao = ed.cp_id_edicao
JOIN eventos.tbl_credenciamento cr ON cr.ce_inscricao = i.cp_id_inscricao
JOIN eventos.tbl_presenca pr ON pr.ce_inscricao = i.cp_id_inscricao
WHERE ed.uf_evento = 'RJ'
  AND pr.tp_origem_registro = 'QRCODE'
GROUP BY
    ed.cp_id_edicao,
    ed.ano_edicao,
    ed.uf_evento,
    pr.tp_origem_registro
ORDER BY total_presencas DESC, ed.cp_id_edicao ASC;

-- Q09 | Requisitos: RF16, RF17, RF26.vi | Tabelas: 4 | Recursos: JOIN, GROUP BY, COUNT
-- Justificativa: Quantifica a utilizacao de beneficios institucionais e o total de descontos aplicados para instituicoes associadas a SBTC em Minas Gerais.
SELECT
    inst.nm_instituicao,
    inst.uf_instituicao,
    ben.tp_beneficio,
    COUNT(ub.cp_id_uso_beneficio) AS qtd_beneficios_usados,
    SUM(ub.vl_desconto_aplicado) AS total_desconto
FROM eventos.tbl_instituicao inst
JOIN eventos.tbl_beneficio_institucional ben ON ben.ce_instituicao = inst.cp_id_instituicao
JOIN eventos.tbl_uso_beneficio ub ON ub.ce_beneficio = ben.cp_id_beneficio
JOIN eventos.tbl_inscricao i ON i.cp_id_inscricao = ub.ce_inscricao
WHERE inst.ind_associada_sbtc = TRUE
  AND inst.uf_instituicao = 'MG'
GROUP BY
    inst.cp_id_instituicao,
    inst.nm_instituicao,
    inst.uf_instituicao,
    ben.tp_beneficio
ORDER BY qtd_beneficios_usados DESC, inst.nm_instituicao ASC;

-- Q10 | Requisitos: RF9, RF25, RE4 | Tabelas: 4 | Recursos: JOIN, GROUP BY, COUNT
-- Justificativa: Monitora o volume de transicoes de status de inscricao para PAGA registradas por usuarios administrativos ativos do perfil FINANCEIRO.
SELECT
    ua.tp_perfil,
    ua.nm_login,
    hist.status_novo,
    COUNT(hist.cp_id_historico) AS total_alteracoes
FROM eventos.tbl_edicao_evento ed
JOIN eventos.tbl_inscricao i ON i.ce_edicao = ed.cp_id_edicao
JOIN eventos.tbl_historico_status_inscricao hist ON hist.ce_inscricao = i.cp_id_inscricao
JOIN eventos.tbl_usuario_admin ua ON ua.cp_id_usuario = hist.ce_usuario_responsavel
WHERE ua.ind_ativo = TRUE
  AND ua.tp_perfil = 'FINANCEIRO'
  AND hist.status_novo = 'PAGA'
GROUP BY
    ua.cp_id_usuario,
    ua.tp_perfil,
    ua.nm_login,
    hist.status_novo
ORDER BY total_alteracoes DESC, ua.nm_login ASC;

-- Q11 | Requisitos: RF1, RF2, RF26.i | Tabelas: 3 | Recursos: JOIN, GROUP BY, COUNT, WINDOW
-- Justificativa: Ranqueia as edicoes co-localizadas (vinculadas a uma edicao agregadora) pelo total de inscritos utilizando funcao de janela RANK().
SELECT
    ev_agg.sg_evento AS evento_agregador,
    ev.sg_evento AS evento_colocalizado,
    ed.ano_edicao,
    COUNT(i.cp_id_inscricao) AS total_inscritos,
    RANK() OVER (PARTITION BY ev_agg.sg_evento ORDER BY COUNT(i.cp_id_inscricao) DESC) AS pos_ranking
FROM eventos.tbl_edicao_evento ed
JOIN eventos.tbl_evento ev ON ev.cp_id_evento = ed.ce_evento
JOIN eventos.tbl_edicao_evento ed_agg ON ed_agg.cp_id_edicao = ed.ce_edicao_agregadora
JOIN eventos.tbl_evento ev_agg ON ev_agg.cp_id_evento = ed_agg.ce_evento
JOIN eventos.tbl_inscricao i ON i.ce_edicao = ed.cp_id_edicao
GROUP BY
    ev_agg.sg_evento,
    ev.sg_evento,
    ed.ano_edicao
ORDER BY ev_agg.sg_evento, pos_ranking ASC;

-- Q12 | Requisitos: RF3, RF4 | Tabelas: 4 | Recursos: JOIN, GROUP BY, COUNT
-- Justificativa: Totaliza associacoes a SBTC e soma de anuidades por regiao geografica e tipo de associacao para participantes brasileiros.
SELECT
    uf.nm_regiao,
    a.tp_associacao,
    COUNT(a.cp_id_associacao) AS total_associacoes,
    SUM(a.vl_anuidade) AS soma_anuidades
FROM eventos.tbl_uf uf
JOIN eventos.tbl_pessoa p ON p.uf_pessoa = uf.cp_cd_uf
JOIN eventos.tbl_associacao_sbtc a ON a.ce_pessoa = p.cp_id_pessoa
JOIN eventos.tbl_inscricao i ON i.ce_pessoa = p.cp_id_pessoa
GROUP BY
    uf.nm_regiao,
    a.tp_associacao
ORDER BY soma_anuidades DESC;

-- Q13 | Requisitos: RF6, RF7 | Tabelas: 4 | Recursos: JOIN, GROUP BY, COUNT
-- Justificativa: Compara a aderencia e os valores medios de evento e associacao SBTC por modalidade (incluindo COMBO) e faixa de preco.
SELECT
    m.cd_modalidade,
    m.tp_associacao,
    f.nm_faixa,
    COUNT(i.cp_id_inscricao) AS qtd_inscricoes,
    AVG(pr.vl_inscricao) AS media_valor_evento,
    AVG(pr.vl_associacao) AS media_valor_associacao
FROM eventos.tbl_preco_inscricao pr
JOIN eventos.tbl_faixa_inscricao f ON f.cp_id_faixa = pr.ce_faixa
JOIN eventos.tbl_modalidade_inscricao m ON m.cp_id_modalidade = pr.ce_modalidade
JOIN eventos.tbl_inscricao i ON i.ce_preco = pr.cp_id_preco
GROUP BY
    m.cd_modalidade,
    m.tp_associacao,
    f.nm_faixa
ORDER BY qtd_inscricoes DESC;

-- Q14 | Requisitos: RF26.ii | Tabelas: 3 | Recursos: JOIN, GROUP BY, COUNT, WINDOW
-- Justificativa: Calcula a evolucao diaria e acumulada de inscricoes ao longo do periodo de vendas por modalidade de evento via janela cumulativa.
SELECT
    ed.modalidade_evento,
    CAST(i.dt_inscricao AS DATE) AS data_inscricao,
    COUNT(i.cp_id_inscricao) AS inscricoes_dia,
    SUM(COUNT(i.cp_id_inscricao)) OVER (
        PARTITION BY ed.modalidade_evento
        ORDER BY CAST(i.dt_inscricao AS DATE)
    ) AS inscricoes_acumuladas
FROM eventos.tbl_evento ev
JOIN eventos.tbl_edicao_evento ed ON ed.ce_evento = ev.cp_id_evento
JOIN eventos.tbl_inscricao i ON i.ce_edicao = ed.cp_id_edicao
WHERE ed.ano_edicao = 2025
GROUP BY
    ed.modalidade_evento,
    CAST(i.dt_inscricao AS DATE)
ORDER BY ed.modalidade_evento, data_inscricao ASC;

-- Q15 | Requisitos: RF9, RF26.iii | Tabelas: 3 | Recursos: JOIN, GROUP BY, COUNT, WINDOW
-- Justificativa: Apura a quantidade e o percentual de inscricoes pagas, pendentes e canceladas dentro de cada modalidade de evento.
SELECT
    ed.modalidade_evento,
    i.status_inscricao,
    COUNT(i.cp_id_inscricao) AS qtd_inscricoes,
    ROUND(
        100.0 * COUNT(i.cp_id_inscricao)
        / SUM(COUNT(i.cp_id_inscricao)) OVER (PARTITION BY ed.modalidade_evento),
        2
    ) AS percentual_modalidade
FROM eventos.tbl_evento ev
JOIN eventos.tbl_edicao_evento ed ON ed.ce_evento = ev.cp_id_evento
JOIN eventos.tbl_inscricao i ON i.ce_edicao = ed.cp_id_edicao
GROUP BY
    ed.modalidade_evento,
    i.status_inscricao
ORDER BY ed.modalidade_evento, qtd_inscricoes DESC;

-- Q16 | Requisitos: RF13, RF14, RF26.v | Tabelas: 3 | Recursos: JOIN, GROUP BY, COUNT
-- Justificativa: Resume o volume e o faturamento de pagamentos via cartao de credito agrupados por bandeira e numero de parcelas.
SELECT
    pc.nm_bandeira,
    pc.nr_parcelas,
    COUNT(p.cp_id_pagamento) AS qtd_pagamentos_cartao,
    SUM(p.vl_pagamento) AS valor_total_cartao
FROM eventos.tbl_inscricao i
JOIN eventos.tbl_pagamento p ON p.ce_inscricao = i.cp_id_inscricao
JOIN eventos.tbl_pagamento_cartao pc ON pc.ce_pagamento = p.cp_id_pagamento
WHERE p.status_pagamento = 'CONFIRMADO'
GROUP BY
    pc.nm_bandeira,
    pc.nr_parcelas
ORDER BY pc.nm_bandeira, valor_total_cartao DESC;

-- Q17 | Requisitos: RF13, RF14, RF26.v | Tabelas: 4 | Recursos: JOIN, GROUP BY, COUNT
-- Justificativa: Contabiliza os pagamentos via boleto bancario e seus montantes por UF da edicao e situacao do pagamento.
SELECT
    ed.uf_evento,
    p.status_pagamento,
    COUNT(pb.ce_pagamento) AS total_boletos,
    SUM(p.vl_pagamento) AS valor_boletos
FROM eventos.tbl_edicao_evento ed
JOIN eventos.tbl_inscricao i ON i.ce_edicao = ed.cp_id_edicao
JOIN eventos.tbl_pagamento p ON p.ce_inscricao = i.cp_id_inscricao
JOIN eventos.tbl_pagamento_boleto pb ON pb.ce_pagamento = p.cp_id_pagamento
GROUP BY
    ed.uf_evento,
    p.status_pagamento
ORDER BY valor_boletos DESC;

-- Q18 | Requisitos: RF14, RF16, RF26.v | Tabelas: 4 | Recursos: JOIN, GROUP BY, COUNT
-- Justificativa: Consolida pagamentos institucionais (faturamento e nota de empenho) por tipo de instituicao, UF e modalidade.
SELECT
    inst.tp_instituicao,
    inst.uf_instituicao,
    p.tp_pagamento,
    COUNT(pi.ce_pagamento) AS qtd_pagamentos,
    SUM(p.vl_pagamento) AS total_pago
FROM eventos.tbl_instituicao inst
JOIN eventos.tbl_pagamento_institucional pi ON pi.ce_instituicao = inst.cp_id_instituicao
JOIN eventos.tbl_pagamento p ON p.cp_id_pagamento = pi.ce_pagamento
JOIN eventos.tbl_inscricao i ON i.cp_id_inscricao = p.ce_inscricao
WHERE p.status_pagamento = 'CONFIRMADO'
GROUP BY
    inst.tp_instituicao,
    inst.uf_instituicao,
    p.tp_pagamento
ORDER BY total_pago DESC;

-- Q19 | Requisitos: RF15, RF26.iv | Tabelas: 4 | Recursos: JOIN, GROUP BY, COUNT
-- Justificativa: Analisa o impacto financeiro dos cancelamentos e reembolsos por UF da edicao e faixa percentual da politica aplicada.
SELECT
    ed.uf_evento,
    pol.pc_reembolso,
    COUNT(can.cp_id_cancelamento) AS total_cancelamentos,
    SUM(can.vl_reembolso) AS total_reembolsado
FROM eventos.tbl_edicao_evento ed
JOIN eventos.tbl_politica_reembolso pol ON pol.ce_edicao = ed.cp_id_edicao
JOIN eventos.tbl_cancelamento can ON can.ce_politica = pol.cp_id_politica
JOIN eventos.tbl_inscricao i ON i.cp_id_inscricao = can.ce_inscricao
GROUP BY
    ed.uf_evento,
    pol.pc_reembolso
ORDER BY total_reembolsado DESC;

-- Q20 | Requisitos: RF22, RF26.ix | Tabelas: 3 | Recursos: JOIN, GROUP BY, COUNT
-- Justificativa: Contabiliza certificados validos (nao revogados) emitidos por UF da edicao e tipo de certificado.
SELECT
    ed.uf_evento,
    cert.tp_certificado,
    COUNT(cert.cp_id_certificado) AS certificados_emitidos
FROM eventos.tbl_certificado cert
JOIN eventos.tbl_pessoa p ON p.cp_id_pessoa = cert.ce_pessoa
JOIN eventos.tbl_edicao_evento ed ON ed.cp_id_edicao = cert.ce_edicao
WHERE cert.ind_revogado = FALSE
GROUP BY
    ed.uf_evento,
    cert.tp_certificado
ORDER BY certificados_emitidos DESC;

-- Q21 | Requisitos: RF23, RF30 | Tabelas: 4 | Recursos: JOIN, GROUP BY, COUNT
-- Justificativa: Mensura a taxa de aceite e recusa por termo e versao nas inscricoes, garantindo rastreabilidade de consentimento LGPD.
SELECT
    t.nm_termo,
    t.nr_versao,
    t.ind_obrigatorio,
    at.ind_aceito,
    COUNT(at.cp_id_aceite) AS total_respostas
FROM eventos.tbl_termo t
JOIN eventos.tbl_aceite_termo at ON at.ce_termo = t.cp_id_termo
JOIN eventos.tbl_inscricao i ON i.cp_id_inscricao = at.ce_inscricao
JOIN eventos.tbl_edicao_evento ed ON ed.cp_id_edicao = i.ce_edicao
GROUP BY
    t.nm_termo,
    t.nr_versao,
    t.ind_obrigatorio,
    at.ind_aceito
ORDER BY t.nm_termo, t.nr_versao, total_respostas DESC;

-- Q22 | Requisitos: RF24 | Tabelas: 4 | Recursos: JOIN, GROUP BY, COUNT
-- Justificativa: Apresenta a composicao das comissoes organizadoras por papel desempenhado e modalidade de realizacao da edicao.
SELECT
    pa.nm_papel,
    ed.modalidade_evento,
    COUNT(co.ce_pessoa) AS total_membros
FROM eventos.tbl_comissao_organizadora co
JOIN eventos.tbl_papel_organizacao pa ON pa.cp_id_papel = co.ce_papel
JOIN eventos.tbl_edicao_evento ed ON ed.cp_id_edicao = co.ce_edicao
JOIN eventos.tbl_pessoa p ON p.cp_id_pessoa = co.ce_pessoa
GROUP BY
    pa.nm_papel,
    ed.modalidade_evento
ORDER BY total_membros DESC;

-- Q23 | Requisitos: RE1 | Tabelas: 3 | Recursos: JOIN, GROUP BY, COUNT
-- Justificativa: Consolida os patrocinios captados, montante contratado e cortesias concedidas por cota e tipo de instituicao patrocinadora.
SELECT
    pat.tp_cota,
    inst.tp_instituicao,
    COUNT(pat.cp_id_patrocinio) AS qtd_patrocinios,
    SUM(pat.vl_patrocinio) AS valor_total_patrocinado,
    SUM(pat.qt_inscricoes_cortesia) AS total_cortesias
FROM eventos.tbl_patrocinio pat
JOIN eventos.tbl_instituicao inst ON inst.cp_id_instituicao = pat.ce_instituicao
JOIN eventos.tbl_edicao_evento ed ON ed.cp_id_edicao = pat.ce_edicao
GROUP BY
    pat.tp_cota,
    inst.tp_instituicao
ORDER BY valor_total_patrocinado DESC;

-- Q24 | Requisitos: RE2, RF11, RF29 | Tabelas: 4 | Recursos: JOIN, GROUP BY, COUNT
-- Justificativa: Monitora a demanda reprimida na lista de espera por tipo de atividade com capacidade limitada e situacao na fila.
SELECT
    at.tp_atividade,
    le.status_espera,
    COUNT(le.cp_id_lista_espera) AS qtd_em_espera
FROM eventos.tbl_lista_espera le
JOIN eventos.tbl_atividade at ON at.cp_id_atividade = le.ce_atividade
JOIN eventos.tbl_edicao_evento ed ON ed.cp_id_edicao = at.ce_edicao
JOIN eventos.tbl_inscricao i ON i.cp_id_inscricao = le.ce_inscricao
GROUP BY
    at.tp_atividade,
    le.status_espera
ORDER BY qtd_em_espera DESC;

-- Q25 | Requisitos: RE3, RF10 | Tabelas: 4 | Recursos: JOIN, GROUP BY, COUNT
-- Justificativa: Avalia a satisfacao dos participantes por modalidade do evento e tipo de atividade com base nas notas submetidas.
SELECT
    ed.modalidade_evento,
    at.tp_atividade,
    COUNT(av.cp_id_avaliacao) AS total_avaliacoes,
    AVG(av.nr_nota) AS nota_media
FROM eventos.tbl_avaliacao_atividade av
JOIN eventos.tbl_inscricao_atividade ia ON ia.cp_id_inscricao_atividade = av.ce_inscricao_atividade
JOIN eventos.tbl_atividade at ON at.cp_id_atividade = ia.ce_atividade
JOIN eventos.tbl_edicao_evento ed ON ed.cp_id_edicao = at.ce_edicao
GROUP BY
    ed.modalidade_evento,
    at.tp_atividade
ORDER BY nota_media DESC;

-- Q26 | Requisitos: RF25, RE4 | Tabelas: 3 | Recursos: JOIN, GROUP BY, COUNT
-- Justificativa: Audita o volume de operacoes administrativas por tabela monitorada, tipo de operacao e perfil do usuario responsavel.
SELECT
    aud.nm_tabela,
    aud.tp_operacao,
    ua.tp_perfil,
    COUNT(aud.cp_id_auditoria) AS qtd_operacoes
FROM eventos.tbl_auditoria aud
JOIN eventos.tbl_usuario_admin ua ON ua.cp_id_usuario = aud.ce_usuario
JOIN eventos.tbl_pessoa p ON p.cp_id_pessoa = ua.ce_pessoa
GROUP BY
    aud.nm_tabela,
    aud.tp_operacao,
    ua.tp_perfil
ORDER BY qtd_operacoes DESC;

-- Q27 | Requisitos: RF2, RF5 | Tabelas: 3 | Recursos: JOIN, GROUP BY, COUNT
-- Justificativa: Quantifica as permissoes de acesso a edicoes co-localizadas configuradas por categoria e UF da edicao.
SELECT
    ed.uf_evento,
    cat.nm_categoria,
    COUNT(ace.ce_edicao) AS qtd_acessos
FROM eventos.tbl_acesso_categoria_edicao ace
JOIN eventos.tbl_categoria_inscricao cat ON cat.cp_id_categoria = ace.ce_categoria
JOIN eventos.tbl_edicao_evento ed ON ed.cp_id_edicao = ace.ce_edicao
GROUP BY
    ed.uf_evento,
    cat.nm_categoria
ORDER BY qtd_acessos DESC;

-- Q28 | Requisitos: RF5, RF10 | Tabelas: 3 | Recursos: JOIN, GROUP BY, COUNT
-- Justificativa: Lista o numero de atividades elegiveis para cada categoria de inscricao e tipo de atividade na programacao.
SELECT
    cat.nm_categoria,
    cat.ind_categoria_autor,
    at.tp_atividade,
    COUNT(ac.ce_atividade) AS atividades_elegiveis
FROM eventos.tbl_atividade_categoria ac
JOIN eventos.tbl_atividade at ON at.cp_id_atividade = ac.ce_atividade
JOIN eventos.tbl_categoria_inscricao cat ON cat.cp_id_categoria = ac.ce_categoria
GROUP BY
    cat.nm_categoria,
    cat.ind_categoria_autor,
    at.tp_atividade
ORDER BY atividades_elegiveis DESC;

-- Q29 | Requisitos: RF3, RF16, RF26.xi | Tabelas: 5 | Recursos: JOIN, GROUP BY, COUNT
-- Justificativa: Contabiliza inscricoes de participantes estrangeiros agrupadas por pais de origem, tipo de vinculo institucional e situacao.
SELECT
    pa.nm_pais,
    vi.tp_vinculo,
    i.status_inscricao,
    COUNT(i.cp_id_inscricao) AS inscricoes_estrangeiros
FROM eventos.tbl_pais pa
JOIN eventos.tbl_pessoa p ON p.pais_pessoa = pa.cp_cd_pais
JOIN eventos.tbl_vinculo_institucional vi ON vi.ce_pessoa = p.cp_id_pessoa
JOIN eventos.tbl_instituicao inst ON inst.cp_id_instituicao = vi.ce_instituicao
JOIN eventos.tbl_inscricao i ON i.ce_pessoa = p.cp_id_pessoa
WHERE pa.cp_cd_pais <> 'BR'
GROUP BY
    pa.nm_pais,
    vi.tp_vinculo,
    i.status_inscricao
ORDER BY inscricoes_estrangeiros DESC;

-- Q30 | Requisitos: RF8, RE4, RF26.xii | Tabelas: 4 | Recursos: JOIN, GROUP BY, COUNT
-- Justificativa: Mede a produtividade da equipe administrativa na analise (aprovacao/rejeicao) de documentos comprobatorios por categoria.
SELECT
    ua.nm_login,
    cat.nm_categoria,
    doc.tp_documento,
    doc.status_documento,
    COUNT(doc.cp_id_documento) AS qtd_analisada
FROM eventos.tbl_documento_comprovacao doc
JOIN eventos.tbl_usuario_admin ua ON ua.cp_id_usuario = doc.ce_usuario_analise
JOIN eventos.tbl_inscricao i ON i.cp_id_inscricao = doc.ce_inscricao
JOIN eventos.tbl_categoria_inscricao cat ON cat.cp_id_categoria = i.ce_categoria
WHERE doc.status_documento IN ('APROVADO', 'REJEITADO')
GROUP BY
    ua.nm_login,
    cat.nm_categoria,
    doc.tp_documento,
    doc.status_documento
ORDER BY qtd_analisada DESC;
