# EventOS -- Projeto MATA60 (Bancos de Dados - UFBA)

Repositorio oficial do projeto **EventOS** (Caso 1 -- MATA60), estruturado por marcos de entrega:

- `Marco 01/`: Entrega 1 (MIDB) -- relatorio inicial, scripts DDL/DML originais e backup inicial.
- `Marco 02/`: Entrega 2 (OCRA -- alinhada ao **Barema Atualizado** e ao feedback da Entrega 1):
  - `Marco 02/Docs/Relatorio_Final_EventOs_Marco2.pdf`: Relatorio completo no padrao **Capitulo de Livros da SBC** (com pacote LaTeX/Overleaf em `Docs/latex_sbc/` e `Docs/Relatorio_SBC_Marco2_Overleaf.zip`).
  - `Marco 02/Modelagem/`: Modelos **Conceitual (Peter Chen)** e **Logico (43 tabelas)** produzidos nativamente no **BrModelo 3.31** (arquivos `.brM3` + imagens PNG em alta resolucao).
  - `Marco 02/sql/`: Scripts DDL modulares (`01_ddl_00_schema.sql` a `01_ddl_11_auditoria.sql`) e unificado (`01_ddl_completo.sql`), carga de dados sintetica em **SQL ANSI puro** (`02_dml_povoamento.sql` -- 709.972 registros sem `COPY`/`setval`), 50 consultas (`02_consultas_intermediarias.sql` e `03_consultas_avancadas.sql`), 3 planos de otimizacao por indexacao (`04_*`, `05_*`, `06_*` + scripts de reset `04b`, `05b`, `06b`) e suite de testes de integridade (`07_testes_integridade.sql`).
  - `Marco 02/eventOs_backup.sql`: Script unificado completo (DDL + DML em SQL ANSI ISO/IEC 9075) reproduzivel diretamente no PostgreSQL 16/17/18 e pgAdmin 4.
  - `Marco 02/Docs/resultados_benchmark_tempos.txt`: Log completo das 1.600 execucoes reais via `EXPLAIN ANALYZE`.

Consulte [`Marco 02/README.md`](Marco%2002/README.md) para o roteiro completo de reproducao apenas com PostgreSQL e pgAdmin 4.
