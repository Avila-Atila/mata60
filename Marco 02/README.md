# EventOS -- Marco 2 (OCRA): Guia de Reproducao

Todos os artefatos desta entrega obedecem estritamente ao padrao **ISO/IEC 9075 (SQL ANSI)** e sao 100% reproduziveis utilizando **exclusivamente PostgreSQL (16, 17 ou 18) e pgAdmin 4**, sem necessidade de scripts externos (sem Python, Node ou Cypress).

## 1. Estrutura da Pasta `Marco 02/`

- `Docs/Relatorio_Final_EventOs_Marco2.pdf` -- Relatorio final no modelo Capitulo de Livros da SBC.
- `Docs/Relatorio_SBC_Marco2_Overleaf.zip` -- Pacote LaTeX pronto para compilacao no Overleaf.
- `Docs/resultados_benchmark_tempos.txt` -- Registro completo das 1.600 execucoes reais (`EXPLAIN ANALYZE`).
- `Docs/figuras/` -- Graficos comparativos de speedup (300 DPI) e copias dos diagramas BrModelo.
- `Modelagem/` -- Arquivos nativos `.brM3` (BrModelo 3.31) e imagens PNG dos modelos Conceitual (Peter Chen) e Logico (43 tabelas).
- `eventOs_backup.sql` -- Script unificado completo (DDL + 709.972 registros em SQL ANSI puro).
- `sql/` -- Scripts modulares:
  - `01_ddl_00_schema.sql` .. `01_ddl_11_auditoria.sql` (e `01_ddl_completo.sql`)
  - `02_dml_povoamento.sql`
  - `02_consultas_intermediarias.sql` (Q01 a Q30)
  - `03_consultas_avancadas.sql` (Q31 a Q50)
  - `04_otimizacao_plano1_indices_fk.sql` + `04b_drop_plano1_indices.sql`
  - `05_otimizacao_plano2_indices_filtros.sql` + `05b_drop_plano2_indices.sql`
  - `06_otimizacao_plano3_indices_compostos.sql` + `06b_drop_plano3_indices.sql`
  - `07_testes_integridade.sql`

## 2. Reproducao via pgAdmin 4 ou `psql`

### Passo 1 -- Criar o banco vazio
```sql
CREATE DATABASE eventos;
```

### Passo 2 -- Criar o esquema e carregar os dados (escolha uma das duas rotas)
- **Rota A (Unificada -- 1 arquivo):** execute `Marco 02/eventOs_backup.sql` no Query Tool do pgAdmin 4 ou via:
  ```bash
  psql -U postgres -d eventos -v ON_ERROR_STOP=1 -f "Marco 02/eventOs_backup.sql"
  ```
- **Rota B (Modular -- arquivo por arquivo):** execute em ordem `01_ddl_00_schema.sql` ate `01_ddl_11_auditoria.sql` (todos qualificam explicitamente o esquema `eventos.`), seguidos de `02_dml_povoamento.sql`.

### Passo 3 -- Atualizar estatisticas e validar consultas (Baseline)
```sql
VACUUM ANALYZE;
```
Execute as 50 consultas em `sql/02_consultas_intermediarias.sql` e `sql/03_consultas_avancadas.sql`.

### Passo 4 -- Reproduzir os 3 Planos de Otimizacao por Indexacao
1. **Plano 1 (FKs):** execute `sql/04_otimizacao_plano1_indices_fk.sql`, rode `VACUUM ANALYZE;` e avalie Q01--Q10 e Q31--Q40 com `EXPLAIN ANALYZE`. Ao terminar, execute `sql/04b_drop_plano1_indices.sql`.
2. **Plano 2 (FKs + Filtros):** execute `sql/05_otimizacao_plano2_indices_filtros.sql`, rode `VACUUM ANALYZE;`, avalie as 20 consultas e depois execute `sql/05b_drop_plano2_indices.sql`.
3. **Plano 3 (Compostos e Cobertura):** execute `sql/06_otimizacao_plano3_indices_compostos.sql`, rode `VACUUM ANALYZE;` e avalie as 20 consultas (para retornar ao Baseline, execute `sql/06b_drop_plano3_indices.sql`).
