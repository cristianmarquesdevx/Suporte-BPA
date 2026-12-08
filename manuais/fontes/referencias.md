---
title: "Referências Oficiais Consultadas — Manuais BPA, SIA e Firebird"
doc_version: "1.0"
date: "08/12/2026"
responsavel: "SEMUSA — Suporte BPA"
classificacao: "Uso interno"
---

# Referências Oficiais Consultadas

Este documento lista todas as fontes oficiais e confiáveis consultadas para a elaboração dos três manuais técnicos, indicando qual manual cada fonte sustenta e o que foi extraído de cada uma.

---

## 1. Portal SIA / DATASUS (Ministério da Saúde)

| URL | Acesso em | Manual(is) sustentado(s) | Conteúdo extraído |
|-----|-----------|--------------------------|-------------------|
| <https://sia.datasus.gov.br/versao/listar_ftp_bpa.php> | 08/12/2026 | 01-bpamag0501.md | Lista oficial de arquivos BPA: `BPAMAG0501.exe` (25/11/2026, 7,4 MB), `BPA_LEIAME.txt`, `Layout_Exportacao_BPA.pdf`. Confirma nome, data, tamanho, origem FTP. |
| <https://sia.datasus.gov.br/versao/listar_ftp_sia.php> | 08/12/2026 | 02-bdsia202611a.md | Lista oficial de arquivos SIA: `BDSIA202611a.exe` (12/11/2026, 9,7 MB), histórico completo de BDSIA desde 2008, `INSTALA.TXT`, `LERNOTAS.TXT`, `SIA0610.exe`, `versaominima.txt`. Confirma nomenclatura `BDSIAAAAMML.exe`. |
| <https://sia.datasus.gov.br/documentos/documentos.php> | 08/12/2026 | 01, 02, 03 | Seção "Documentos do SIA": PDFs `Manual-Instalacao-SIA-2019.pdf`, `Passo_a_passo_instalador_SIA.pdf`, `Manual_Operacional_SIA_v2.pdf`, `Manual_Operacional_FPO_v2.pdf`. Seção "Documentos do BPA": `Manual_Operacional_BPA.pdf`, `Layout_Exportacao_BPA.pdf`. Seção "Documentos": manuais Firebird Win7/Vista legados. |
| <https://sia.datasus.gov.br/documentos/listar_ftp_bpa.php> | 08/12/2026 | 01 | PDFs do BPA: `Manual_Operacional_BPA.pdf` (06/05/2013), `Layout_Exportacao_BPA.pdf` (09/07/2026), formulários BPA-I/C. |
| <https://sia.datasus.gov.br/documentos/listar_ftp_sia.php> | 08/12/2026 | 02 | PDFs do SIA: `Manual-Instalacao-SIA-2019.pdf` (12/12/2019, 3,5 MB), `Passo_a_passo_instalador_SIA.pdf` (20/05/2024, 381 KB), `Manual_Operacional_SIA_v2.pdf` (03/08/2016), `MANUAL_INSTALACAO_SIA.pdf` (29/05/2013). |
| <https://wiki.saude.gov.br/sia/index.php/BPA> | 08/12/2026 | 01 | **Manual Operacional do BPA (wiki oficial)** — conteúdo completo: instalação (duplo clique no BPAMAG, extração 7-Zip, pasta `C:\DATASUS\BPA`, `bpamag.exe`, atalho, 1ª execução cria base, login `MESTRE`/`A`, cadastro usuário, gestor, competência, importação BDSIA, equipes, interface, digitação BPA-C/I, relatórios, consistência, backup, exportação). Print screens de telas. Regras de instrumento de registro (Portaria SAS/MS 1.362/2013). Atualização automática via menu Operação → Configurar Download. |
| <https://wiki.saude.gov.br/sia/index.php/Portal_do_SIA> | 08/12/2026 | 01, 02 | Descrição do portal: disponibiliza versões, manuais, layouts, acompanhamento de remessas. |
| <http://w3.datasus.gov.br/sia/index.php?area=0401> | 08/12/2026 (referenciado) | 01, 02 | Lista manuais vigentes: "MANUAL DE INSTALAÇÃO SIA/SUS", "MANUAL TÉCNICO OPERACIONAL SIA/SUS". |
| <ftp://arpoador.datasus.gov.br/siasus/BPA/BPAMAG0501.exe> | 08/12/2026 | 01 | Fonte primária do binário BPAMAG0501.exe. |
| <ftp://arpoador.datasus.gov.br/siasus/sia/BDSIA202611a.exe> | 08/12/2026 | 02 | Fonte primária do binário BDSIA202611a.exe. |
| <ftp://arpoador.datasus.gov.br/siasus/Documentos/sia/Manual-Instalacao-SIA-2019.pdf> | 08/12/2026 | 02 | Manual oficial instalação SIA 2019 (3,5 MB) — procedimentos de instalação do SIA, atualização de tabelas via BDSIA, configuração de pastas, usuários, competências. |
| <ftp://arpoador.datasus.gov.br/siasus/Documentos/sia/Passo_a_passo_instalador_SIA.pdf> | 08/12/2026 | 02 | Passo a passo instalador SIA (maio/2024, 381 KB) — versão mais recente do procedimento de instalação/atualização do SIA e importação de BDSIA. |
| <ftp://arpoador.datasus.gov.br/siasus/Documentos/sia/Manual_Operacional_SIA_v2.pdf> | 08/12/2026 | 02 | Manual operacional SIA v2 (ago/2016) — operação do SIA, processamento, tabelas. |
| <ftp://arpoador.datasus.gov.br/siasus/Documentos/BPA/Manual_Operacional_BPA.pdf> | 08/12/2026 | 01 | Manual operacional BPA (mai/2013) — base histórica de operação. |
| <ftp://arpoador.datasus.gov.br/siasus/Documentos/Manual_Instalacao_FIREBIRD_Win7.pdf> | 08/12/2026 | 03 | Manual DATASUS legado de instalação Firebird no Windows 7 — referência histórica de procedimento DATASUS para Firebird. |

---

## 2. Firebird Project (Official)

| URL | Acesso em | Manual(is) sustentado(s) | Conteúdo extraído |
|-----|-----------|--------------------------|-------------------|
| <https://firebirdsql.org/en/server-packages/> | 08/12/2026 | 03 | Página oficial de downloads: versões atuais (5.0, 4.0, 3.0), arquiteturas (Win32, Win64), tamanhos dos instaladores (ex.: FB 3.0.14 Win32 ~7 MB, x64 ~10 MB). |
| <https://firebirdsql.org/en/firebird-3-0-14/> | 08/12/2026 | 03 | Detalhes do Firebird 3.0.14 (abr/2026): release notes, quick start guide, arquivos de download com nomes/pesos. Confirma porta padrão 3050, serviço Windows, Guardian, Superserver/Classic/SuperClassic, segurança (Srp, Win_Sspi, WireCrypt), `security3.fdb`, `gbak`, `isql`, `nbackup`. |
| <https://firebirdsql.org/manual/qsg3.html> | 08/12/2026 | 03 | **Firebird 3 Quick Start Guide** (versão 5.7, abr/2024) — fonte primária para: kits de instalação, pré-requisitos, drives de instalação, instalador vs. zip, modos de servidor, instalação no Windows (Admin, serviço, Guardian, senha SYSDBA), múltiplos servidores, teste de instalação (ping, serviços, `isql`), instalação cliente-only, locais padrão de disco (Windows: `C:\Program Files\Firebird\Firebird_3_0`, `firebird.conf`, `databases.conf`, `security3.fdb`, `fbclient.dll`, plugins, UDF, intl, exemplos), gerenciamento de usuários (SQL `CREATE/ALTER/DROP USER`, `RDB$ADMIN`, `SYSDBA.password`), segurança (senha, aliases, `DatabaseAccess`, `Providers`, autenticação, `WireCrypt`, `Win_Sspi`, mapeamento `trusted_auth`), backup/restore (`gbak`), corrupção (forced writes, restore running, login during restore). |
| <https://firebirdsql.org/manual/qsg25-installing.html> | 08/12/2026 | 03 | Firebird 2.5 Quick Start (instalação) — referência complementar para diferenças 2.5 vs 3.0 (Guardian, `security2.fdb`, `gsec` deprecado no 3.0). |
| <https://firebirdsql.org/en/release-notes/> | 08/12/2026 | 03 | Índice de Release Notes de todas as versões — essencial para *Compatibility Issues* e *Installation Notes* ao atualizar. |
| <https://github.com/FirebirdSQL/firebird/releases> | 08/12/2026 | 03 | Releases oficiais no GitHub — binários, changelogs, assets (`.exe`, `.zip`, `.tar.gz`, debug). |
| <https://github.com/FirebirdSQL/firebird/blob/master/doc/install_windows_manually.txt> | 08/12/2026 | 03 | Instalação manual do Firebird como serviço no Windows (passos: parar instância existente, descompactar, registrar serviço `instsvc.exe`, configurar `firebird.conf`, iniciar). Útil para rollback/múltiplas instâncias. |
| <https://www.firebirdsql.org/ipl/> / <https://www.firebirdsql.org/idpl/> | 08/12/2026 | 03 | Licenças IPL e IDPL — base legal de uso/distribuição. |

---

## 3. Fontes Complementares Reconhecidas

| Fonte | Manual(is) | Conteúdo |
|-------|------------|----------|
| **GitHub RenatoKR/SIASUS** (<https://github.com/RenatoKR/SIASUS>) | 01, 02 | Espelho comunitário dos arquivos FTP DATASUS (BPA, BDSIA) atualizado diariamente via Actions. Confirma nomenclatura, histórico, hashes. Útil para cruzamento de tamanhos/datas. |
| **Manual Operacional BPA (PDF SES-DF)** (<https://info.saude.df.gov.br/wp-content/uploads/2023/11/Manual_Operacional_BPA.pdf>) | 01 | Versão acessível do manual operacional BPA (2023) — confirma procedimentos de instalação, login `MESTRE`/`A`, importação BDSIA, backup, exportação. |
| **Manual Instalação SIA 2010 (SES-RS)** (<http://www1.saude.rs.gov.br/dados/1273242971714Manual_Instalacao_SIA2010.pdf>) | 02 | Manual histórico SIA 2010 — base conceitual de BDSIA como "pacote de tabelas com atualizações mensais dos bancos de dados do SIA, principalmente dos procedimentos do SIGTAP". |
| **Manual Operacional SIA 2010 (SES-RS)** (<http://www1.saude.rs.gov.br/dados/1273242960988Manual_Operacional_SIA2010.pdf>) | 02 | Confirma: "Atualizações do APAC-Mag e BDSIA são feitas de maneira simples e fora da interface do aplicativo. Basta executar as versões dos arquivos...". |
| **POP HC-UFTM 2023** (<https://www.gov.br/hubrasil/.../pop-hc-uftm-ugpia-005-instalacao-atualizacao-dos-sistemas-de-faturamento-do-sus-versao-3.pdf>) | 01, 02, 03 | Procedimento Operacional Padrão de hospital universitário — fluxo oficial: acessar sia.datasus.gov.br → Versões do Sistema → BPA/SIA → baixar executáveis → instalar/atualizar. Valida janela de manutenção, backup, validação. |
| **Cartilha Sistemas DATASUS (BVSMS)** (<https://bvsms.saude.gov.br/bvs/publicacoes/cartilha_sistemas_aplicacoes_datasus.pdf>) | 01, 02 | Contexto geral dos sistemas SIA/SUS, BPA, SIGTAP, faturamento. |
| **e-Gestão e-SUS** (<https://egestao.esus.com.br/datasus-status/programas>) | 01 | Status de disponibilidade dos programas DATASUS (BPA, SIA, APAC, etc.) — confirma `BPAMAG0501.exe` 25/11/2026 7,4 MB. |

---

## 4. Mapeamento: Fonte → Seção do Manual

### Manual 01 — BPAMAG0501.md

| Seção | Fontes principais |
|-------|-------------------|
| Identificação do arquivo | Portal SIA listar_ftp_bpa.php, FTP DATASUS, hash calculado localmente |
| Antes de começar (pré-requisitos) | Wiki BPA (instalação), Firebird QSG3, manual POP HC-UFTM |
| Segurança e backup | Wiki BPA (backup/restore menu), Firebird QSG3 (gbak), POP HC-UFTM |
| Instalação limpa | **Wiki BPA (seção Instalação)** — passo a passo oficial com prints; POP HC-UFTM |
| Atualização existente | Wiki BPA ("arquivo de instalação é ao mesmo tempo instalador e atualizador"), Firebird QSG3 (preservação de base) |
| Validação pós-instalação | Wiki BPA (teste digitação, consistência, backup, exportação, relatório) |
| Rollback | Firebird QSG3 (backup/restore), boas práticas DATASUS |
| Solução de problemas | Wiki BPA (erro conexão, instrumento registro, competência), Firebird QSG3, experiência operacional |

### Manual 02 — BDSIA202611a.md

| Seção | Fontes principais |
|-------|-------------------|
| Identificação do arquivo | Portal SIA listar_ftp_sia.php, FTP DATASUS, GitHub SIASUS, hash calculado |
| Extração do BDSIA | Portal SIA (descrição "executar o arquivo"), manual SIA 2010/2019 (BDSIA como autoextrator), POP HC-UFTM |
| Importação no BPA | **Wiki BPA (Passo 3 — Importação da Tabela SUS)** — procedimento oficial: Menu Operação → Importar Tabelas Nacionais do KIT BPA → selecionar pasta extraída → Importar |
| Importação no SIA | Manual-Instalacao-SIA-2019.pdf, Passo_a_passo_instalador_SIA.pdf (2024) |
| Atualização de revisão (a→b→c) | Histórico FTP SIA (múltiplas revisões por mês), notas técnicas DATASUS (reprocessamento competências) |
| Validação | Wiki BPA (rodapé mostra versão KIT), manual SIA (logs) |
| Rollback | Firebird QSG3 (gbak restore), wiki BPA (backup antes) |
| Solução de problemas | Wiki BPA (tabelas não importam, procedimento não encontrado, valores zerados), manual SIA, experiencia |

### Manual 03 — Firebird.md

| Seção | Fontes principais |
|-------|-------------------|
| Identificação do arquivo | Hash calculado localmente; Firebird downloads page (tamanhos oficiais 3.0.14: 7/10 MB) → nota sobre tamanho atípico |
| Antes de começar | Firebird QSG3 (3.2.1 Before installation, 3.2.2 Drives, 3.2.4 Server modes, 3.2.5 Windows) |
| Segurança e backup | Firebird QSG3 (7.1 Backup, 7.2 How to corrupt), QSG3 3.2.1 (uninstall old, hunt DLLs) |
| Instalação limpa | **Firebird QSG3 (3.2.5 Installing on Windows)** — telas do instalador, Admin, serviço, Guardian, senha SYSDBA, componentes, modo servidor; `firebird.conf` defaults; firewall |
| Atualização / Migração | Firebird QSG3 (3.2.1 "Firebird 3 won't open databases created by older versions... back up all databases... restore later"), Release Notes (Compatibility Issues), `security_database.sql` upgrade script |
| Validação | Firebird QSG3 (3.4 Testing: ping, service check, isql), `gbak`/`nbackup` docs |
| Rollback | Firebird QSG3 (uninstall, manual install `install_windows_manually.txt`), boas práticas |
| Solução de problemas | Firebird QSG3 (common issues), Release Notes, `firebird.log`, `gfix`, `gstat`, `gbak` errors, experiência DBA |
| Boas práticas | Firebird QSG3 (5.2 Security, 5.3 Admin tools, 7 Protecting data), documentação de performance (`DefaultDbCachePages`, `ForcedWrites`, sweep), segurança (WireCrypt, Providers, DatabaseAccess, aliases) |

---

## 5. Observações sobre Confiabilidade

- **Fontes primárias (máxima confiança):** Portal SIA (sia.datasus.gov.br), FTP DATASUS (arpoador.datasus.gov.br), Wiki DATASUS (wiki.saude.gov.br), Firebird.org (documentação oficial), GitHub FirebirdSQL (código/fontes).
- **Fontes secundárias (alta confiança):** Manuais PDF oficiais no FTP DATASUS (Manual-Instalacao-SIA-2019.pdf, Passo_a_passo_instalador_SIA.pdf, Manual_Operacional_BPA.pdf), POP HC-UFTM (procedimento operacional validado por hospital universitário federal).
- **Fontes terciárias (corroboração):** GitHub RenatoKR/SIASUS (espelho confiável), e-Gestão (status programas), manuais estaduais (SES-DF, SES-RS) — usados para confirmar procedimentos descritos nas primárias.
- **Não foram usadas:** blogs não-oficiais, vídeos YouTube, fóruns não-moderados, Scribd, sites de download de terceiros.

---

## 6. Hashes Calculados Localmente (Prova de Integridade)

| Arquivo | Tamanho (bytes) | SHA-256 | Data/Hora cálculo |
|---------|-----------------|---------|-------------------|
| `BPAMAG0501.exe` | 7.785.512 | `56681AA73A69FE5AE7A8610198053EF36D11A63C62C51140D189E6749F593113` | 08/12/2026 |
| `BDSIA202611a.exe` | 10.199.349 | `32A7ABF953B18E9CC26817E65C2F8C4D7D8CE9CAA0A112141CE252ACD5B3FAB2` | 08/12/2026 |
| `setup_fire_windows_10.exe` | 2.865.169 | `5D942F12CA5A9296A6C603498D79B0472F034CB90D3A32418CF4D7C2343A230D` | 08/12/2026 |

> **Comando usado:** `Get-FileHash -Algorithm SHA256 <caminho>` no PowerShell (Windows 10/11).

---