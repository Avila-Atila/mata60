-- Consultas Intermediárias (Q01 a Q30) - Marco 2
-- Regra 7: Mínimo de 3 tabelas e pelo menos 2 entre JOIN, GROUP BY, WINDOW e COUNT
-- (Todas utilizam JOIN, GROUP BY e COUNT)

SET search_path TO eventos;

-- Q01 - Requisito: RF1, RF5, RF26.i (Número de inscritos por evento e categoria)
-- Justificativa: Conta o total de inscritos e a média do valor de inscrição por evento e categoria nas edições presenciais da Bahia.
SELECT
    ev.sg_evento,
    ev.nm_evento,
    ed.ano_edicao,
    cat.nm_categoria,
    COUNT(i.cp_id_inscricao) AS total_inscritos,
    AVG(i.vl_total_inscricao) AS media_valor
FROM tbl_evento ev
JOIN tbl_edicao_evento ed ON ed.ce_evento = ev.cp_id_evento
JOIN tbl_inscricao i ON i.ce_edicao = ed.cp_id_edicao
JOIN tbl_categoria_inscricao cat ON cat.cp_id_categoria = i.ce_categoria
GROUP BY
    ev.cp_id_evento,
    ev.sg_evento,
    ev.nm_evento,
    ev.ds_evento,
    ed.ano_edicao,
    ed.modalidade_evento,
    ed.uf_evento,
    cat.nm_categoria,
    cat.ds_categoria
HAVING ed.modalidade_evento = 'PRESENCIAL'
   AND ed.uf_evento = 'BA'
ORDER BY total_inscritos DESC;

-- Q02 - Requisito: RF13, RF14, RF26.v (Receita por categoria e forma de pagamento)
-- Justificativa: Soma o valor arrecadado e conta os pagamentos confirmados em boleto por categoria de inscrição.
SELECT
    ed.cp_id_edicao,
    cat.nm_categoria,
    pag.tp_pagamento,
    COUNT(pag.cp_id_pagamento) AS qtd_pagamentos,
    SUM(pag.vl_pagamento) AS receita_confirmada
FROM tbl_edicao_evento ed
JOIN tbl_inscricao i ON i.ce_edicao = ed.cp_id_edicao
JOIN tbl_categoria_inscricao cat ON cat.cp_id_categoria = i.ce_categoria
JOIN tbl_pagamento pag ON pag.ce_inscricao = i.cp_id_inscricao
GROUP BY
    ed.cp_id_edicao,
    ed.cidade_evento,
    cat.nm_categoria,
    cat.ds_categoria,
    pag.tp_pagamento,
    pag.status_pagamento
HAVING pag.status_pagamento = 'CONFIRMADO'
   AND pag.tp_pagamento = 'BOLETO'
ORDER BY receita_confirmada DESC;

-- Q03 - Requisito: RF8, RF26.xii (Documentos comprobatórios pendentes de análise)
-- Justificativa: Lista a quantidade de documentos pendentes de análise por edição e categoria em SP.
SELECT
    ed.cp_id_edicao,
    ed.cidade_evento,
    cat.nm_categoria,
    doc.tp_documento,
    COUNT(doc.cp_id_documento) AS total_pendentes
FROM tbl_edicao_evento ed
JOIN tbl_inscricao i ON i.ce_edicao = ed.cp_id_edicao
JOIN tbl_categoria_inscricao cat ON cat.cp_id_categoria = i.ce_categoria
JOIN tbl_documento_comprovacao doc ON doc.ce_inscricao = i.cp_id_inscricao
GROUP BY
    ed.cp_id_edicao,
    ed.cidade_evento,
    ed.uf_evento,
    cat.nm_categoria,
    cat.ds_categoria,
    doc.tp_documento,
    doc.status_documento
HAVING doc.status_documento = 'PENDENTE'
   AND ed.uf_evento = 'SP'
ORDER BY total_pendentes DESC;

-- Q04 - Requisito: RF10, RF11, RF26.vii (Participantes inscritos em atividades com vagas limitadas)
-- Justificativa: Mostra a quantidade de inscritos ativos e a receita gerada nos minicursos pagos de cada edição.
SELECT
    ed.cp_id_edicao,
    at.nm_atividade,
    at.tp_atividade,
    at.nr_capacidade,
    COUNT(ia.cp_id_inscricao_atividade) AS inscritos_ativos,
    SUM(ia.vl_cobrado) AS receita_atividade
FROM tbl_edicao_evento ed
JOIN tbl_atividade at ON at.ce_edicao = ed.cp_id_edicao
JOIN tbl_inscricao_atividade ia ON ia.ce_atividade = at.cp_id_atividade
JOIN tbl_inscricao i ON i.cp_id_inscricao = ia.ce_inscricao
GROUP BY
    ed.cp_id_edicao,
    ed.cidade_evento,
    at.cp_id_atividade,
    at.nm_atividade,
    at.tp_atividade,
    at.nr_capacidade,
    at.ind_inscricao_adicional,
    ia.status_item
HAVING at.ind_inscricao_adicional = TRUE
   AND ia.status_item = 'ATIVO'
   AND at.tp_atividade = 'MINICURSO'
ORDER BY inscritos_ativos DESC;

-- Q05 - Requisito: RF16, RF26.xi (Distribuição dos participantes por instituição e UF)
-- Justificativa: Conta as inscrições concluídas de participantes vinculados a instituições da Bahia.
SELECT
    inst.uf_instituicao,
    inst.sg_instituicao,
    inst.tp_instituicao,
    COUNT(i.cp_id_inscricao) AS total_inscricoes
FROM tbl_instituicao inst
JOIN tbl_vinculo_institucional vi ON vi.ce_instituicao = inst.cp_id_instituicao
JOIN tbl_pessoa p ON p.cp_id_pessoa = vi.ce_pessoa
JOIN tbl_inscricao i ON i.ce_pessoa = p.cp_id_pessoa
GROUP BY
    inst.cp_id_instituicao,
    inst.nm_instituicao,
    inst.uf_instituicao,
    inst.sg_instituicao,
    inst.tp_instituicao,
    i.status_inscricao
HAVING i.status_inscricao = 'CONCLUIDA'
   AND inst.uf_instituicao = 'BA'
ORDER BY total_inscricoes DESC;

-- Q06 - Requisito: RF12, RF26.iv (Formação do valor da inscrição e receita por edição)
-- Justificativa: Soma os valores cobrados de taxa de publicação não estornada por evento e edição.
SELECT
    ev.sg_evento,
    ed.cp_id_edicao,
    it.tp_item,
    COUNT(it.cp_id_item) AS qtd_lancamentos,
    SUM(it.vl_item) AS valor_total_item
FROM tbl_evento ev
JOIN tbl_edicao_evento ed ON ed.ce_evento = ev.cp_id_evento
JOIN tbl_inscricao i ON i.ce_edicao = ed.cp_id_edicao
JOIN tbl_item_financeiro it ON it.ce_inscricao = i.cp_id_inscricao
GROUP BY
    ev.sg_evento,
    ev.nm_evento,
    ev.ds_evento,
    ed.cp_id_edicao,
    it.tp_item,
    it.ind_estornado
HAVING it.ind_estornado = FALSE
   AND it.tp_item = 'TAXA_PUBLICACAO'
ORDER BY valor_total_item DESC;

-- Q07 - Requisito: RF18, RF19 (Trabalhos científicos e cobertura de publicação)
-- Justificativa: Conta quantos autores estão vinculados a artigos completos já publicados com cobertura ativa.
SELECT
    ed.cp_id_edicao,
    tr.tp_trabalho,
    tr.status_trabalho,
    COUNT(au.ce_pessoa) AS total_autores_vinculados
FROM tbl_edicao_evento ed
JOIN tbl_trabalho tr ON tr.ce_edicao = ed.cp_id_edicao
JOIN tbl_autoria au ON au.ce_trabalho = tr.cp_id_trabalho
JOIN tbl_cobertura_trabalho cob ON cob.ce_trabalho = tr.cp_id_trabalho
GROUP BY
    ed.cp_id_edicao,
    ed.cidade_evento,
    tr.tp_trabalho,
    tr.status_trabalho,
    cob.status_cobertura
HAVING cob.status_cobertura = 'ATIVA'
   AND tr.status_trabalho = 'PUBLICADO'
   AND tr.tp_trabalho = 'ARTIGO_COMPLETO'
ORDER BY total_autores_vinculados DESC;

-- Q08 - Requisito: RF20, RF21, RF26.x (Quantidade de participantes credenciados e presença)
-- Justificativa: Contabiliza os registros de presença de participantes credenciados nas edições do RJ.
SELECT
    ed.cp_id_edicao,
    ed.uf_evento,
    pr.tp_origem_registro,
    COUNT(pr.cp_id_presenca) AS total_presencas
FROM tbl_edicao_evento ed
JOIN tbl_inscricao i ON i.ce_edicao = ed.cp_id_edicao
JOIN tbl_credenciamento cr ON cr.ce_inscricao = i.cp_id_inscricao
JOIN tbl_presenca pr ON pr.ce_inscricao = i.cp_id_inscricao
GROUP BY
    ed.cp_id_edicao,
    ed.cidade_evento,
    ed.uf_evento,
    pr.tp_origem_registro
HAVING ed.uf_evento = 'RJ'
ORDER BY total_presencas DESC;

-- Q09 - Requisito: RF16, RF17, RF26.vi (Utilização de benefícios institucionais)
-- Justificativa: Verifica a quantidade de benefícios utilizados e o desconto concedido para instituições associadas de MG.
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
GROUP BY
    inst.cp_id_instituicao,
    inst.nm_instituicao,
    inst.sg_instituicao,
    inst.uf_instituicao,
    inst.ind_associada_sbtc,
    ben.tp_beneficio
HAVING inst.ind_associada_sbtc = TRUE
   AND inst.uf_instituicao = 'MG'
ORDER BY qtd_beneficios_usados DESC;

-- Q10 - Requisito: RF9, RF25, RE4 (Rastreabilidade do histórico de status de inscrições)
-- Justificativa: Conta as alterações de status para PAGA feitas por usuários ativos do perfil FINANCEIRO.
SELECT
    ua.tp_perfil,
    ua.nm_login,
    hist.status_novo,
    COUNT(hist.cp_id_historico) AS total_alteracoes
FROM tbl_edicao_evento ed
JOIN tbl_inscricao i ON i.ce_edicao = ed.cp_id_edicao
JOIN tbl_historico_status_inscricao hist ON hist.ce_inscricao = i.cp_id_inscricao
JOIN tbl_usuario_admin ua ON ua.cp_id_usuario = hist.ce_usuario_responsavel
GROUP BY
    ua.cp_id_usuario,
    ua.tp_perfil,
    ua.nm_login,
    ua.ind_ativo,
    hist.status_novo
HAVING ua.ind_ativo = TRUE
   AND ua.tp_perfil = 'FINANCEIRO'
   AND hist.status_novo = 'PAGA'
ORDER BY total_alteracoes DESC;

-- Q11 - Requisito: RF1, RF2 (Eventos co-localizados e edições agregadoras)
-- Justificativa: Conta o número de inscrições nas edições vinculadas a uma edição agregadora.
SELECT
    ev.sg_evento,
    ed.cp_id_edicao,
    ed.ce_edicao_agregadora,
    COUNT(i.cp_id_inscricao) AS total_inscritos
FROM tbl_evento ev
JOIN tbl_edicao_evento ed ON ed.ce_evento = ev.cp_id_evento
JOIN tbl_inscricao i ON i.ce_edicao = ed.cp_id_edicao
WHERE ed.ce_edicao_agregadora IS NOT NULL
GROUP BY
    ev.sg_evento,
    ed.cp_id_edicao,
    ed.ce_edicao_agregadora
ORDER BY total_inscritos DESC;

-- Q12 - Requisito: RF3, RF4 (Associação à SBTC por UF)
-- Justificativa: Mostra a quantidade de associações na SBTC e o valor somado de anuidades por UF do participante.
SELECT
    p.uf_pessoa,
    a.tp_associacao,
    COUNT(a.cp_id_associacao) AS total_associacoes,
    SUM(a.vl_anuidade) AS soma_anuidades
FROM tbl_pessoa p
JOIN tbl_associacao_sbtc a ON a.ce_pessoa = p.cp_id_pessoa
JOIN tbl_inscricao i ON i.ce_pessoa = p.cp_id_pessoa
GROUP BY
    p.uf_pessoa,
    a.tp_associacao
ORDER BY soma_anuidades DESC;

-- Q13 - Requisito: RF6, RF7 (Faixas de preço e modalidade COMBO)
-- Justificativa: Compara a quantidade de inscrições e a média de valores cobrados por modalidade e faixa de lote.
SELECT
    m.cd_modalidade,
    m.tp_associacao,
    f.nm_faixa,
    COUNT(i.cp_id_inscricao) AS qtd_inscricoes,
    AVG(pr.vl_inscricao) AS media_valor_evento,
    AVG(pr.vl_associacao) AS media_valor_associacao
FROM tbl_preco_inscricao pr
JOIN tbl_faixa_inscricao f ON f.cp_id_faixa = pr.ce_faixa
JOIN tbl_modalidade_inscricao m ON m.cp_id_modalidade = pr.ce_modalidade
JOIN tbl_inscricao i ON i.ce_preco = pr.cp_id_preco
GROUP BY
    m.cd_modalidade,
    m.tp_associacao,
    f.nm_faixa
ORDER BY qtd_inscricoes DESC;

-- Q14 - Requisito: RF26.ii (Evolução das inscrições por data de realização)
-- Justificativa: Agrupa a quantidade de inscrições realizadas por data e modalidade da edição.
SELECT
    CAST(i.dt_inscricao AS DATE) AS data_inscricao,
    ed.modalidade_evento,
    COUNT(i.cp_id_inscricao) AS inscricoes_no_dia
FROM tbl_evento ev
JOIN tbl_edicao_evento ed ON ed.ce_evento = ev.cp_id_evento
JOIN tbl_inscricao i ON i.ce_edicao = ed.cp_id_edicao
GROUP BY
    CAST(i.dt_inscricao AS DATE),
    ed.modalidade_evento
ORDER BY data_inscricao ASC;

-- Q15 - Requisito: RF9, RF26.iii (Quantidade de inscrições pagas, pendentes e canceladas)
-- Justificativa: Contabiliza o total de inscrições em cada situação por modalidade do evento.
SELECT
    ed.modalidade_evento,
    i.status_inscricao,
    COUNT(i.cp_id_inscricao) AS quantidade_inscricoes
FROM tbl_evento ev
JOIN tbl_edicao_evento ed ON ed.ce_evento = ev.cp_id_evento
JOIN tbl_inscricao i ON i.ce_edicao = ed.cp_id_edicao
GROUP BY
    ed.modalidade_evento,
    i.status_inscricao
ORDER BY ed.modalidade_evento, quantidade_inscricoes DESC;

-- Q16 - Requisito: RF14 (Pagamentos via cartão de crédito por bandeira e parcelas)
-- Justificativa: Agrupa os pagamentos feitos com cartão por bandeira e número de parcelas.
SELECT
    pc.nm_bandeira,
    pc.nr_parcelas,
    COUNT(p.cp_id_pagamento) AS qtd_pagamentos_cartao,
    SUM(p.vl_pagamento) AS valor_total
FROM tbl_inscricao i
JOIN tbl_pagamento p ON p.ce_inscricao = i.cp_id_inscricao
JOIN tbl_pagamento_cartao pc ON pc.ce_pagamento = p.cp_id_pagamento
GROUP BY
    pc.nm_bandeira,
    pc.nr_parcelas
ORDER BY pc.nm_bandeira, valor_total DESC;

-- Q17 - Requisito: RF14 (Pagamentos via boleto bancário por UF da edição)
-- Justificativa: Conta o total de boletos gerados e a soma dos valores por UF e status do pagamento.
SELECT
    ed.uf_evento,
    p.status_pagamento,
    COUNT(pb.ce_pagamento) AS total_boletos,
    SUM(p.vl_pagamento) AS valor_boletos
FROM tbl_edicao_evento ed
JOIN tbl_inscricao i ON i.ce_edicao = ed.cp_id_edicao
JOIN tbl_pagamento p ON p.ce_inscricao = i.cp_id_inscricao
JOIN tbl_pagamento_boleto pb ON pb.ce_pagamento = p.cp_id_pagamento
GROUP BY
    ed.uf_evento,
    p.status_pagamento
ORDER BY ed.uf_evento, total_boletos DESC;

-- Q18 - Requisito: RF14, RF16 (Pagamentos institucionais por faturamento e nota de empenho)
-- Justificativa: Soma os valores de pagamentos institucionais por tipo de instituição e modalidade.
SELECT
    inst.tp_instituicao,
    inst.uf_instituicao,
    p.tp_pagamento,
    COUNT(pi.ce_pagamento) AS qtd_pagamentos,
    SUM(p.vl_pagamento) AS total_pago
FROM tbl_instituicao inst
JOIN tbl_pagamento_institucional pi ON pi.ce_instituicao = inst.cp_id_instituicao
JOIN tbl_pagamento p ON p.cp_id_pagamento = pi.ce_pagamento
JOIN tbl_inscricao i ON i.cp_id_inscricao = p.ce_inscricao
GROUP BY
    inst.tp_instituicao,
    inst.uf_instituicao,
    p.tp_pagamento
ORDER BY total_pago DESC;

-- Q19 - Requisito: RF15, RF26.iv (Cancelamentos e reembolsos por edição)
-- Justificativa: Calcula o total de cancelamentos e a soma de reembolsos por UF da edição e percentual da política.
SELECT
    ed.uf_evento,
    pol.pc_reembolso,
    COUNT(can.cp_id_cancelamento) AS total_cancelamentos,
    SUM(can.vl_reembolso) AS total_reembolsado
FROM tbl_edicao_evento ed
JOIN tbl_politica_reembolso pol ON pol.ce_edicao = ed.cp_id_edicao
JOIN tbl_cancelamento can ON can.ce_politica = pol.cp_id_politica
JOIN tbl_inscricao i ON i.cp_id_inscricao = can.ce_inscricao
GROUP BY
    ed.uf_evento,
    pol.pc_reembolso
ORDER BY total_reembolsado DESC;

-- Q20 - Requisito: RF22 (Certificados emitidos por tipo e UF)
-- Justificativa: Conta a quantidade de certificados válidos emitidos por tipo e UF da edição.
SELECT
    ed.uf_evento,
    cert.tp_certificado,
    COUNT(cert.cp_id_certificado) AS certificados_emitidos
FROM tbl_certificado cert
JOIN tbl_pessoa p ON p.cp_id_pessoa = cert.ce_pessoa
JOIN tbl_edicao_evento ed ON ed.cp_id_edicao = cert.ce_edicao
WHERE cert.ind_revogado = FALSE
GROUP BY
    ed.uf_evento,
    cert.tp_certificado
ORDER BY certificados_emitidos DESC;

-- Q21 - Requisito: RF23, RF30 (Aceite de termos de consentimento nas inscrições)
-- Justificativa: Conta quantos participantes aceitaram ou recusaram cada versão dos termos de consentimento.
SELECT
    t.nr_versao,
    t.ind_obrigatorio,
    at.ind_aceito,
    COUNT(at.cp_id_aceite) AS total_respostas
FROM tbl_termo t
JOIN tbl_aceite_termo at ON at.ce_termo = t.cp_id_termo
JOIN tbl_inscricao i ON i.cp_id_inscricao = at.ce_inscricao
JOIN tbl_edicao_evento ed ON ed.cp_id_edicao = i.ce_edicao
GROUP BY
    t.nr_versao,
    t.ind_obrigatorio,
    at.ind_aceito
ORDER BY total_respostas DESC;

-- Q22 - Requisito: RF24 (Organização dos eventos e papéis na comissão)
-- Justificativa: Lista o total de integrantes da comissão organizadora por papel e modalidade da edição.
SELECT
    pa.nm_papel,
    ed.modalidade_evento,
    COUNT(co.ce_pessoa) AS total_membros
FROM tbl_comissao_organizadora co
JOIN tbl_papel_organizacao pa ON pa.cp_id_papel = co.ce_papel
JOIN tbl_edicao_evento ed ON ed.cp_id_edicao = co.ce_edicao
JOIN tbl_pessoa p ON p.cp_id_pessoa = co.ce_pessoa
GROUP BY
    pa.nm_papel,
    ed.modalidade_evento
ORDER BY total_membros DESC;

-- Q23 - Requisito: RE1 (Gestão de patrocínios por cota e tipo de instituição)
-- Justificativa: Soma o valor patrocinado e o total de cortesias concedidas por cota de patrocínio.
SELECT
    pat.tp_cota,
    inst.tp_instituicao,
    COUNT(pat.cp_id_patrocinio) AS qtd_patrocinios,
    SUM(pat.vl_patrocinio) AS valor_total_patrocinado,
    SUM(pat.qt_inscricoes_cortesia) AS total_cortesias
FROM tbl_patrocinio pat
JOIN tbl_instituicao inst ON inst.cp_id_instituicao = pat.ce_instituicao
JOIN tbl_edicao_evento ed ON ed.cp_id_edicao = pat.ce_edicao
GROUP BY
    pat.tp_cota,
    inst.tp_instituicao
ORDER BY valor_total_patrocinado DESC;

-- Q24 - Requisito: RE2, RF11, RF29 (Lista de espera em atividades com capacidade limitada)
-- Justificativa: Conta quantos inscritos estão na lista de espera por tipo de atividade e status na fila.
SELECT
    at.tp_atividade,
    le.status_espera,
    COUNT(le.cp_id_lista_espera) AS qtd_em_espera
FROM tbl_lista_espera le
JOIN tbl_atividade at ON at.cp_id_atividade = le.ce_atividade
JOIN tbl_edicao_evento ed ON ed.cp_id_edicao = at.ce_edicao
JOIN tbl_inscricao i ON i.cp_id_inscricao = le.ce_inscricao
GROUP BY
    at.tp_atividade,
    le.status_espera
ORDER BY qtd_em_espera DESC;

-- Q25 - Requisito: RE3, RF10 (Avaliação de atividades pelos participantes)
-- Justificativa: Calcula a quantidade de avaliações e a nota média recebida por tipo de atividade.
SELECT
    ed.modalidade_evento,
    at.tp_atividade,
    COUNT(av.cp_id_avaliacao) AS total_avaliacoes,
    AVG(av.nr_nota) AS nota_media
FROM tbl_avaliacao_atividade av
JOIN tbl_inscricao_atividade ia ON ia.cp_id_inscricao_atividade = av.ce_inscricao_atividade
JOIN tbl_atividade at ON at.cp_id_atividade = ia.ce_atividade
JOIN tbl_edicao_evento ed ON ed.cp_id_edicao = at.ce_edicao
GROUP BY
    ed.modalidade_evento,
    at.tp_atividade
ORDER BY nota_media DESC;

-- Q26 - Requisito: RF25, RE4 (Auditoria de operações administrativas)
-- Justificativa: Conta quantas operações foram registradas na tabela de auditoria por tabela e perfil de usuário.
SELECT
    aud.nm_tabela,
    aud.tp_operacao,
    ua.tp_perfil,
    COUNT(aud.cp_id_auditoria) AS qtd_operacoes
FROM tbl_auditoria aud
JOIN tbl_usuario_admin ua ON ua.cp_id_usuario = aud.ce_usuario
JOIN tbl_pessoa p ON p.cp_id_pessoa = ua.ce_pessoa
GROUP BY
    aud.nm_tabela,
    aud.tp_operacao,
    ua.tp_perfil
ORDER BY qtd_operacoes DESC;

-- Q27 - Requisito: RF2, RF5 (Acesso de categorias a edições co-localizadas)
-- Justificativa: Conta quantas permissões de acesso a edições existem por categoria e UF.
SELECT
    ed.uf_evento,
    cat.nm_categoria,
    COUNT(ace.ce_edicao) AS qtd_acessos
FROM tbl_acesso_categoria_edicao ace
JOIN tbl_categoria_inscricao cat ON cat.cp_id_categoria = ace.ce_categoria
JOIN tbl_edicao_evento ed ON ed.cp_id_edicao = ace.ce_edicao
GROUP BY
    ed.uf_evento,
    cat.nm_categoria
ORDER BY qtd_acessos DESC;

-- Q28 - Requisito: RF5, RF10 (Elegibilidade de categorias em atividades)
-- Justificativa: Mostra a quantidade de atividades disponíveis para cada categoria de inscrição.
SELECT
    cat.nm_categoria,
    cat.ind_categoria_autor,
    at.tp_atividade,
    COUNT(ac.ce_atividade) AS atividades_elegiveis
FROM tbl_atividade_categoria ac
JOIN tbl_atividade at ON at.cp_id_atividade = ac.ce_atividade
JOIN tbl_categoria_inscricao cat ON cat.cp_id_categoria = ac.ce_categoria
GROUP BY
    cat.nm_categoria,
    cat.ind_categoria_autor,
    at.tp_atividade
ORDER BY atividades_elegiveis DESC;

-- Q29 - Requisito: RF3, RF16 (Participantes estrangeiros e vínculos institucionais)
-- Justificativa: Conta as inscrições de participantes estrangeiros agrupadas por país e tipo de vínculo.
SELECT
    p.pais_pessoa,
    vi.tp_vinculo,
    i.status_inscricao,
    COUNT(i.cp_id_inscricao) AS inscricoes_estrangeiros
FROM tbl_pessoa p
JOIN tbl_vinculo_institucional vi ON vi.ce_pessoa = p.cp_id_pessoa
JOIN tbl_instituicao inst ON inst.cp_id_instituicao = vi.ce_instituicao
JOIN tbl_inscricao i ON i.ce_pessoa = p.cp_id_pessoa
WHERE p.pais_pessoa <> 'BR'
GROUP BY
    p.pais_pessoa,
    vi.tp_vinculo,
    i.status_inscricao
ORDER BY inscricoes_estrangeiros DESC;

-- Q30 - Requisito: RF8, RE4 (Documentos analisados por usuário administrativo)
-- Justificativa: Conta quantos documentos comprobatórios foram aprovados ou rejeitados por cada analista.
SELECT
    ua.nm_login,
    cat.nm_categoria,
    doc.tp_documento,
    doc.status_documento,
    COUNT(doc.cp_id_documento) AS qtd_analisada
FROM tbl_documento_comprovacao doc
JOIN tbl_usuario_admin ua ON ua.cp_id_usuario = doc.ce_usuario_analise
JOIN tbl_inscricao i ON i.cp_id_inscricao = doc.ce_inscricao
JOIN tbl_categoria_inscricao cat ON cat.cp_id_categoria = i.ce_categoria
WHERE doc.status_documento IN ('APROVADO', 'REJEITADO')
GROUP BY
    ua.nm_login,
    cat.nm_categoria,
    doc.tp_documento,
    doc.status_documento
ORDER BY qtd_analisada DESC;
