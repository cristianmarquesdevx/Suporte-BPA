#!/usr/bin/env pwsh
<#
.SYNOPSIS
    Gera os 3 manuais HTML seguindo exatamente o template do exemplo-manual.html

.DESCRIPTION
    Script PowerShell para gerar os manuais BPA, SIA e Firebird
    usando a mesma estrutura visual do template A4.
#>

$BaseDir = Split-Path $PSScriptRoot -Parent
$TemplateDir = Join-Path $BaseDir 'template'
$OutputDir = $BaseDir
$Hoje = '08/12/2026'

# Carregar template CSS para referência (não usado diretamente, mas valida estrutura)
$CssPath = Join-Path $TemplateDir 'manual.css'

# ============================================================
# DADOS DOS 3 MANUAIS
# ============================================================

$Manuais = @(
    @{
        id = 'bpa'
        pasta = 'bpa'
        arquivo = 'manual-bpa.html'
        pdf = 'manual-bpa.pdf'
        titulo = 'BPAMAG0501 (BPA Magnético)'
        tituloCurto = 'BPA Magnético'
        codigo = 'MAN-BPAMAG0501-001'
        arquivoInstalador = 'BPAMAG0501.exe'
        tamanho = '7.785.512 bytes (~7,8 MB)'
        sha256 = '56681AA73A69FE5AE7A8610198053EF36D11A63C62C51140D189E6749F593113'
        tipoEmpacotamento = 'Inno Setup (não assinado digitalmente)'
        versaoRecurso = '"BPA Magnético Setup"'
        fonteOficial = 'sia.datasus.gov.br → aba BPA'
        dependencia = 'Firebird (banco de dados) deve estar instalado e serviço ativo'
        publico = 'Técnicos de TI das unidades de saúde, analistas de suporte SEMUSA e operadores autorizados com acesso administrativo ao Windows.'
        paginas = 11
        secoes = @{
            '1' = @{
                titulo = 'Sobre este manual'
                conteudo = 'Este documento descreve o procedimento de instalação limpa e atualização do <strong>BPA Magnético</strong> (Boletim de Produção Ambulatorial), versão distribuída como <code>BPAMAG0501.exe</code>. O instalador é do tipo <strong>Inno Setup</strong>, funciona tanto para instalação nova quanto para atualização de versão existente, e <strong>não possui assinatura digital</strong> — verifique a origem e o hash SHA-256 antes de executar.'
                publico = 'Público-alvo: técnicos de TI das unidades de saúde, analistas de suporte SEMUSA e operadores autorizados com acesso administrativo ao Windows.'
                fonte = 'Fonte oficial: Portal SIA/DATASUS — <a href="https://sia.datasus.gov.br" target="_blank" rel="noopener">sia.datasus.gov.br</a> (aba BPA). O instalador neste repositório é cópia do arquivo oficial para uso interno da SEMUSA.'
                alerta = 'Os binários do DATASUS <strong>não são assinados digitalmente</strong>. Antes de executar:<ol><li>Confira o <strong>SHA-256</strong> acima com o hash do arquivo recebido.</li><li>Confirme a origem (portal oficial <code>sia.datasus.gov.br</code> ou repositório interno SEMUSA).</li><li>Execute em estação de teste antes de aplicar em produção.</li></ol>'
            }
            '2' = @{
                titulo = 'Identificação do arquivo'
                tabela = @(
                    @('Nome do arquivo', '<code>BPAMAG0501.exe</code>'),
                    @('Tamanho', '7.785.512 bytes (~7,8 MB)'),
                    @('SHA-256', '<code class="mono">56681AA73A69FE5AE7A8610198053EF36D11A63C62C51140D189E6749F593113</code>'),
                    @('Tipo', 'Instalador Inno Setup (autoextraível)'),
                    @('Assinatura digital', '<strong>Não assinado</strong> — conferir hash antes de executar'),
                    @('Versão do recurso', '"BPA Magnético Setup" (descrição do arquivo)'),
                    @('Origem oficial', '<code>sia.datasus.gov.br</code> → aba BPA → download'),
                    @('Dependência crítica', '<strong>Firebird</strong> (banco de dados) instalado e serviço ativo')
                )
                nota = 'O BPA Magnético <strong>não instala programa</strong> isoladamente; ele é o sistema principal que depende do Firebird e das tabelas SIA (BDSIA).'
            }
            '3' = @{
                titulo = 'Antes de começar'
                prereqs = @(
                    @('Sistema operacional', 'Windows 10 ou 11 (64 bits), preferencialmente com atualizações de segurança aplicadas.'),
                    @('Privilégios administrativos', 'Conta de usuário com <strong>direitos de administrador local</strong> (necessário para instalar serviço, gravar em <code>Program Files</code> e registrar DLLs).'),
                    @('Firebird instalado e rodando', 'Serviço "Firebird Guardian" ou "Firebird Server" ativo (<code>services.msc</code>). Porta <strong>3050/TCP</strong> liberada no firewall local (ou exceção para <code>fbserver.exe</code> / <code>fbguard.exe</code>). Cliente <code>fbclient.dll</code> (e <code>gds32.dll</code> se legado) acessível no <code>PATH</code> do sistema ou na pasta do BPA.'),
                    @('Espaço em disco', 'Mínimo <strong>2 GB livres</strong> na unidade de destino (instalador + tabelas + banco de dados).'),
                    @('Rede', 'Acesso à intranet municipal para validação de tabelas e sincronização, se aplicável.'),
                    @('Janela de manutenção', 'Agende fora do horário de pico de atendimento (recomendado: final de expediente ou fim de semana).')
                )
                recomendados = @(
                    'Ponto de restauração do Windows criado (<code>SystemPropertiesProtection.exe</code>).',
                    'Backup da pasta de instalação atual do BPA (ex.: <code>C:\DATASUS\BPA</code> ou <code>C:\BPA</code>).',
                    'Backup do banco de dados Firebird (<code>.fdb</code>) via <code>gbak</code>.',
                    'Cópia do <code>BPA_LEIAME.txt</code> ou notas de versão, se disponível no portal.'
                )
                backupAviso = '<strong>Nunca atualize o BPA sem antes fazer backup do banco Firebird (<code>.fdb</code>)</strong>. Use <code>gbak</code> (instalado com o Firebird):<pre class="mono"><code>gbak -b -v -user SYSDBA -password masterkey localhost/3050:C:\DATASUS\BPA\DADOS\BPA.FDB C:\Backup\BPA_antes_atualizacao_$(date +%Y%m%d).gbk</code></pre>Guarde o <code>.gbk</code> em local seguro e teste a restauração em ambiente isolado.'
                pontoRestauracao = 'Crie um ponto de restauração antes de iniciar: <code>SystemPropertiesProtection.exe</code> → Criar → "Pré-atualização BPA".'
            }
            '4' = @{
                titulo = 'Instalação limpa (estação sem BPA prévio)'
                contexto = 'Estação de trabalho que nunca teve o BPA instalado, ou onde a pasta anterior foi removida completamente.'
                passos = @(
                    @('Prepare o Firebird', 'Se ainda não houver Firebird na máquina, instale-o <strong>antes</strong> do BPA (ver manual do Firebird). Confirme que o serviço está <strong>Iniciado</strong> e o tipo de inicialização é <strong>Automático</strong>.'),
                    @('Obtenha o instalador', 'Copie <code>BPAMAG0501.exe</code> para uma pasta local (ex.: <code>C:\Instaladores\BPA\</code>). <strong>Não execute de compartilhamento de rede</strong>.'),
                    @('Execute como administrador', 'Clique com o botão direito em <code>BPAMAG0501.exe</code> → <strong>Executar como administrador</strong>.'),
                    @('Assistente de instalação', '<strong>Tela de boas-vindas</strong> → <strong>Avançar</strong>.<br><strong>Licença</strong> → <strong>Aceito os termos</strong> → <strong>Avançar</strong>.<br><strong>Diretório de destino:</strong> aceite o padrão sugerido (ex.: <code>C:\DATASUS\BPA</code> ou <code>C:\BPA</code>). <strong>Anote este caminho</strong> — será necessário para configurar o acesso ao banco.<br><strong>Componentes:</strong> mantenha todos marcados (programa + tabelas + utilitários).<br><strong>Instalar</strong> → aguarde a conclusão (descompactação, registro de DLLs, criação de atalhos).'),
                    @('Configuração inicial do BPA', 'Abra o BPA (atalho na Área de Trabalho ou Menu Iniciar).<br>Na primeira execução, o sistema solicitará o <strong>caminho do banco de dados</strong> (ex.: <code>localhost/3050:C:\DATASUS\BPA\DADOS\BPA.FDB</code>).<br>Informe usuário <code>SYSDBA</code> e senha do Firebird (padrão <code>masterkey</code>, <strong>altere em produção</strong>).<br>Se for a primeira instalação na unidade, o BPA criará o banco vazio e solicitará importação das tabelas.'),
                    @('Importação das tabelas SIA (BDSIA)', 'Baixe o kit de tabelas atual (<code>BDSIA202611a.exe</code> ou versão mais recente do portal).<br>No BPA, menu <strong>Tabelas → Importar tabelas SIA</strong> → aponte para o executável do BDSIA extraído.<br>Aguarde a importação de todas as tabelas (procedimentos, CID, CEP, faixa de APAC/RAAS, etc.).'),
                    @('Cadastro da unidade e gestor', 'Menu <strong>Cadastros → Unidade de Saúde</strong> → preencha CNES, nome, endereço, competência inicial.<br>Menu <strong>Cadastros → Gestor</strong> → informe dados do responsável técnico.'),
                    @('Teste de funcionamento', 'Lance um atendimento de teste (paciente fictício, procedimento simples).<br>Gere um relatório de produção (BPA) e confira se não há erros de conexão ou tabela ausente.')
                )
                dica = 'Mantenha a pasta de extração do BDSIA até confirmar que a importação foi bem-sucedida e a competência foi processada no SIA.'
            }
            '5' = @{
                titulo = 'Atualização de uma instalação existente (preservando dados)'
                contexto = 'Estação que já possui BPA funcional, com banco de dados e dados de produção. O instalador Inno Setup <strong>atualiza os arquivos do programa</strong> mas <strong>não apaga nem sobrescreve o banco de dados (<code>.fdb</code>)</strong> nem as tabelas importadas.'
                passos = @(
                    @('Faça backup completo (obrigatório)', 'Banco Firebird: <code>gbak -b ...</code> (ver seção Segurança e backup).<br>Pasta de instalação: copie <code>C:\DATASUS\BPA</code> (ou pasta equivalente) para <code>C:\Backup\BPA_antes_$(date +%Y%m%d)</code>.'),
                    @('Feche o BPA e aplicações relacionadas', 'Encerre o BPA Magnético, o gerenciador de banco (se aberto) e qualquer outro programa que possa travar arquivos na pasta de instalação.'),
                    @('Pare o serviço do Firebird (recomendado)', '<code>net stop "Firebird Guardian"</code> e <code>net stop "Firebird Server"</code> — evita travas durante a substituição de DLLs cliente (<code>fbclient.dll</code>, <code>gds32.dll</code>).'),
                    @('Execute o instalador como administrador', '<code>BPAMAG0501.exe</code> → <strong>Executar como administrador</strong>.<br>O Inno Setup detectará a instalação anterior e perguntará se deseja <strong>atualizar</strong>. Confirme.<br>Mantenha o <strong>mesmo diretório de destino</strong> da instalação original.<br>Não marque "Remover dados do usuário" ou opções semelhantes, se apresentadas.'),
                    @('Reinicie o serviço do Firebird', '<code>net start "Firebird Guardian"</code> (o Guardian inicia o Server automaticamente).'),
                    @('Abra o BPA e valide', 'O programa deve abrir direto no banco existente (não pedir configuração de conexão). Verifique se a <strong>versão exibida no rodapé/sobre</strong> corresponde à nova (ex.: 05.01 ou conforme tela inicial).'),
                    @('Atualize as tabelas SIA (BDSIA) — sempre após atualizar o programa', 'Baixe o <code>BDSIA</code> mais recente (versão obrigatória vigente).<br>No BPA: <strong>Tabelas → Importar tabelas SIA</strong> → selecione o executável do BDSIA.<br>Confirme a substituição das tabelas antigas.<br><strong>Importante:</strong> a importação <strong>não apaga dados de produção</strong> (atendimentos, pacientes), apenas atualiza as tabelas de domínio (procedimentos, CID, CEP, faixas, etc.).'),
                    @('Validação pós-atualização', 'Ver seção Validação pós-instalação.')
                )
                aviso = 'Se a atualização falhar, <strong>não tente contornar mensagens de erro</strong>. Siga o procedimento de reversão (rollback) na seção Como reverter e acione o suporte SEMUSA.'
            }
            '6' = @{
                titulo = 'Validação pós-instalação'
                intro = 'Execute todas as verificações abaixo após instalação limpa ou atualização. Registre as evidências no chamado de suporte ou planilha de controle da unidade.'
                tabela = @(
                    @('1', 'Versão do programa', 'Menu Ajuda → Sobre / rodapé da tela principal', 'Captura de tela com versão'),
                    @('2', 'Conexão com Firebird', 'Abrir BPA → logar → acessar qualquer cadastro', 'Sem erro "Unable to complete network request"'),
                    @('3', 'Tabelas SIA importadas', 'Menu Tabelas → Procedimentos → contar registros', 'Número compatível com versão do BDSIA'),
                    @('4', 'Lançamento de teste', 'Inserir atendimento fictício → gravar → consultar', 'Registro aparece na grade'),
                    @('5', 'Geração de BPA', 'Menu Relatórios → Produção Ambulatorial → gerar', 'Arquivo <code>.txt</code> válido (sem erros de layout)'),
                    @('6', 'Serviço Firebird ativo', '<code>services.msc</code> → Firebird Guardian = Em execução', 'Captura do services.msc'),
                    @('7', 'Porta 3050 ouvindo', '<code>netstat -an | findstr 3050</code>', '<code>TCP 0.0.0.0:3050 LISTENING</code>')
                )
                dica = 'Registre todas as evidências no chamado de suporte ou planilha de controle da unidade.'
            }
            '7' = @{
                titulo = 'Como reverter (rollback)'
                intro = 'Se a atualização causar falha irrecuperável (erro ao abrir, banco corrompido, tabelas incompatíveis):'
                passos = @(
                    @('Pare o Firebird', '<code>net stop "Firebird Guardian"</code> / <code>net stop "Firebird Server"</code>.'),
                    @('Restaure a pasta do programa', 'Renomeie a pasta atual (ex.: <code>C:\DATASUS\BPA</code> → <code>C:\DATASUS\BPA_falhou</code>) e copie o backup da pasta anterior para o local original.'),
                    @('Restaure o banco de dados (se foi alterado ou corrompido)', '<pre class="mono"><code>gbak -c -v -user SYSDBA -password masterkey C:\Backup\BPA_antes_atualizacao_YYYYMMDD.gbk localhost/3050:C:\DATASUS\BPA\DADOS\BPA.FDB</code></pre><p class="small"><strong>ATENÇÃO:</strong> O restore <strong>sobrescreve</strong> o banco atual. Só faça se tiver certeza de que o backup está íntegro.</p>'),
                    @('Reinicie o Firebird e teste', '<code>net start "Firebird Guardian"</code> e teste a abertura do BPA.'),
                    @('Se persistir, acione o suporte SEMUSA', 'Envie log de erro, hash do instalador usado e print da tela de erro.')
                )
                perigo = 'Rollback de base <strong>APAGA dados digitados após o backup</strong>. Só execute se houver backup válido. Registre o que será perdido.'
            }
            '8' = @{
                titulo = 'Solução de problemas'
                tabela = @(
                    @('"Unable to complete network request to host"', 'Firebird parado ou porta 3050 bloqueada', 'Iniciar serviço no <code>services.msc</code>; liberar porta no firewall'),
                    @('"Your user name and password are not defined"', 'Senha do SYSDBA incorreta ou não configurada no BPA', 'Verificar/atualizar senha no menu Configuração do BPA'),
                    @('Tabelas SIA vazias ou desatualizadas', 'BDSIA não importado após atualização', 'Executar <strong>Tabelas → Importar tabelas SIA</strong> com BDSIA vigente'),
                    @('Erro "File not found: fbclient.dll"', 'Cliente Firebird não no PATH ou versão 32/64 bits incompatível', 'Copiar <code>fbclient.dll</code> (e <code>gds32.dll</code>) para a pasta do BPA ou adicionar <code>$(Firebird)\bin</code> ao PATH do sistema'),
                    @('Instalador falha com "Access denied"', 'Sem privilégios de administrador', 'Executar como administrador (botão direito → Executar como administrador)'),
                    @('Após atualização, BPA abre mas dá erro ao gravar', 'Permissão de escrita na pasta de dados / banco', 'Verificar se usuário tem controle total em <code>C:\DATASUS\BPA\DADOS</code>'),
                    @('Versão exibida não confere com instalador', 'Atalhos apontando para instalação antiga / pasta errada', 'Verificar propriedades do atalho; reinstalar no diretório correto')
                )
            }
            '9' = @{
                titulo = 'Checklist final'
                intro = 'Antes de liberar o uso, confira os itens abaixo. Marque cada caixa após a validação e anexe as evidências ao chamado.'
                checklist = @(
                    'Hash SHA-256 do <code>BPAMAG0501.exe</code> conferido com o informado neste manual.',
                    'Ponto de restauração do Windows criado.',
                    'Backup do banco Firebird (<code>.gbk</code>) realizado e validado.',
                    'Backup da pasta de instalação do BPA copiado para local seguro.',
                    'Firebird instalado, serviço ativo, porta 3050 acessível.',
                    'Instalador executado <strong>como administrador</strong>.',
                    'Diretório de destino <strong>idêntico</strong> ao da instalação anterior (em atualização).',
                    'Serviço Firebird reiniciado após instalação/atualização.',
                    'BPA abre, conecta ao banco e exibe versão correta.',
                    '<strong>Tabelas SIA (BDSIA) importadas</strong> com versão obrigatória vigente.',
                    'Teste de lançamento e geração de BPA concluído sem erros.',
                    'Evidências (prints, logs) anexadas ao chamado/registro da unidade.',
                    'Responsável técnico assina/registra a conclusão.'
                )
                nota = 'O checklist pode ser impresso e assinado. Em caso de item não aplicável, registre a justificativa no campo de observações.'
                registro = $true
            }
            '10' = @{
                titulo = 'Suporte'
                card = @{
                    titulo = 'Suporte técnico SEMUSA'
                    texto = 'Abra um chamado com a equipe responsável antes de realizar alterações fora do procedimento padrão.'
                    dados = @(
                        @('E-mail', '<a href="mailto:gecav.semusa@portovelho.ro.gov.br">gecav.semusa@portovelho.ro.gov.br</a>'),
                        @('Atendimento', 'Dias úteis, conforme expediente da SEMUSA'),
                        @('Informe ao abrir chamado', 'Código do manual (<code>MAN-BPAMAG0501-001</code>), versão do manual (<code>1.0 (08/12/2026)</code>), hash do instalador usado, versão do Windows e do Firebird na estação, descrição do erro / print da tela / log do <code>gbak</code> se houver.')
                    )
                }
                fontes = @(
                    'Portal SIA/DATASUS: <a href="https://sia.datasus.gov.br" target="_blank" rel="noopener">sia.datasus.gov.br</a> (aba BPA → downloads)',
                    'Manual Operacional BPA Magnético (DATASUS) — estrutura de instalação e dependência do Firebird',
                    'POP HC-UFTM "Instalação/Atualização dos Sistemas de Faturamento do SUS" (Gov.br)',
                    'Wiki DATASUS RJ — BPA: <a href="https://wiki.saude.gov.br/sia/index.php/BPA" target="_blank" rel="noopener">wiki.saude.gov.br/sia/index.php/BPA</a>'
                )
                lacunas = @(
                    'Versão exata exibida pelo instalador <code>BPAMAG0501.exe</code> (não encontrada em strings estáticas).',
                    'Caminho padrão de instalação usado pela SEMUSA (<code>C:\DATASUS\BPA</code>, <code>C:\BPA</code>, outro?).',
                    'Senha padrão do SYSDBA adotada nas unidades (recomenda-se alterar de <code>masterkey</code>).',
                    'Procedimento oficial de importação do BDSIA no BPA atual (pode variar entre versões do programa).',
                    'Necessidade de reiniciar a estação após a atualização (não documentado oficialmente).'
                )
            }
            '11' = @{
                titulo = 'Histórico de revisões'
                tabela = @(
                    @('1.0', '08/12/2026', 'Criação inicial baseada em fontes oficiais DATASUS (Portal SIA, FTP, Wiki, POP HC-UFTM) e análise estática do binário.', 'SEMUSA — Suporte BPA'),
                    @('—', '—', '[Preencher na próxima revisão]', '[Preencher]')
                )
                proxima = 'Próxima revisão: a definir após homologação do instalador em ambiente de teste e validação dos itens de lacunas.'
            }
        }
    }
    @{
        id = 'sia'
        pasta = 'sia'
        arquivo = 'manual-sia.html'
        pdf = 'manual-sia.pdf'
        titulo = 'BDSIA/SIA-SUS (BDSIA202611a.exe)'
        tituloCurto = 'BDSIA/SIA-SUS'
        codigo = 'MAN-BDSIA202611a-001'
        arquivoInstalador = 'BDSIA202611a.exe'
        tamanho = '10.199.349 bytes (~9,7 MB)'
        sha256 = '32A7ABF953B18E9CC26817E65C2F8C4D7D8CE9CAA0A112141CE252ACD5B3FAB2'
        tipoEmpacotamento = 'Autoextrator 7-Zip SFX (Console) — v4.58 beta'
        versaoRecurso = '7z Console SFX v4.58 beta'
        fonteOficial = 'sia.datasus.gov.br/versao/listar_ftp_sia.php • FTP: arpoador.datasus.gov.br/siasus/sia/'
        dependencia = 'BPA Magnético e/ou SIA instalados; Firebird rodando'
        publico = 'Técnicos de TI, analistas de faturamento, operadores de BPA/SIA, gestores de TI de secretarias municipais/estaduais.'
        paginas = 10
        secoes = @{
            '1' = @{
                titulo = 'Sobre este manual'
                conteudo = 'Este documento descreve os procedimentos para <strong>extração e aplicação das tabelas nacionais do SIA/SUS</strong> contidas no arquivo <strong>BDSIA202611a.exe</strong>, distribuído oficialmente pelo Ministério da Saúde/DATASUS via Portal do SIA (<a href="https://sia.datasus.gov.br" target="_blank" rel="noopener">sia.datasus.gov.br</a>).'
                extra = 'O <strong>BDSIA</strong> (Base de Dados do SIA) é o pacote mensal de tabelas atualizadas — procedimentos do SIGTAP, valores, financiamentos, CID, CBO, municípios, complexidade, tipo de financiamento, etnia, caráter de atendimento, equipes, entre outros. Ele <strong>não é um sistema executável</strong>; é um conjunto de arquivos de dados que devem ser <strong>extraídos</strong> e depois <strong>importados</strong> no BPA Magnético e/ou no SIA (Sistema de Informações Ambulatoriais).'
                publico = 'Público-alvo: técnicos de TI, analistas de faturamento, operadores de BPA/SIA, gestores de TI de secretarias municipais/estaduais.'
                alerta = 'Os binários do DATASUS <strong>não são assinados digitalmente</strong>. Antes de executar:<ol><li>Confira a origem (deve ser <code>ftp://arpoador.datasus.gov.br/siasus/sia/</code> ou <code>https://sia.datasus.gov.br</code>).</li><li>Verifique o <strong>SHA-256</strong> do arquivo contra o valor conhecido.</li><li>Execute como <strong>Administrador</strong> apenas após validação.</li><li>O BDSIA é um <strong>autoextrator 7-Zip SFX (Console, versão do recurso 4.58 beta)</strong> — comportamento padrão de extrator 7-Zip.</li></ol>'
            }
            '2' = @{
                titulo = 'Identificação do arquivo'
                tabela = @(
                    @('Nome do arquivo', '<code>BDSIA202611a.exe</code>'),
                    @('Descrição', 'Pacote de tabelas SIA/SUS — competência 11/2026, revisão "a"'),
                    @('Tamanho confirmado', '10.199.349 bytes (≈ 9,7 MB)'),
                    @('SHA-256', '<code class="mono">32A7ABF953B18E9CC26817E65C2F8C4D7D8CE9CAA0A112141CE252ACD5B3FAB2</code>'),
                    @('Data no portal DATASUS', '12/11/2026'),
                    @('Nomenclatura', '<code>BDSIA</code> + <code>AAAA</code> (ano) + <code>MM</code> (mês competência) + <code>L</code> (letra de revisão: a, b, c...)'),
                    @('Tipo de arquivo', 'Autoextrator 7-Zip SFX (Console) — versão do recurso 4.58 beta'),
                    @('Conteúdo típico', 'Arquivos <code>.DBF</code>, <code>.TAB</code>, <code>.C</code>, <code>.IDX</code>, <code>.FPT</code>, layouts, dicionários — tabelas SIGTAP, valores, CID, CBO, municípios, financiamento, equipes, etc.'),
                    @('Fonte oficial', '<a href="https://sia.datasus.gov.br/versao/listar_ftp_sia.php" target="_blank" rel="noopener">sia.datasus.gov.br/versao/listar_ftp_sia.php</a> · FTP: <code>ftp://arpoador.datasus.gov.br/siasus/sia/BDSIA202611a.exe</code>')
                )
                nota = 'O BDSIA <strong>não instala programa</strong>. Ele apenas <strong>descompacta arquivos de tabela</strong> em uma pasta. A "instalação" efetiva ocorre quando esses arquivos são <strong>importados</strong> no BPA (Menu Operação → Importar Tabelas Nacionais do KIT BPA) ou no SIA (conforme manual do SIA).'
            }
            '3' = @{
                titulo = 'Antes de começar'
                prereqs = @(
                    @('BPA Magnético instalado', 'Versão compatível (ver rodapé do BPA: versão do sistema + versão do KIT).'),
                    @('Ou SIA instalado', 'Conforme manual de instalação do SIA/SUS.'),
                    @('Firebird rodando', 'Necessário para importação no BPA (base de dados ativa).'),
                    @('Espaço em disco', '~50–100 MB livres para extração temporária + espaço na base.'),
                    @('Permissões', 'Usuário com direitos de <strong>Administrador</strong> para extrair; usuário operador do BPA/SIA para importar.'),
                    @('Competência correta', 'O BDSIA <strong>deve corresponder</strong> à competência de apresentação configurada no BPA/SIA (Menu Operação → Alterar Competência).')
                )
                janela = @(
                    '<strong>Horário:</strong> preferencialmente antes da importação mensal de rotina (início do mês subsequente à competência).',
                    '<strong>Duração:</strong> extração 1–2 min; importação no BPA 2–10 min (depende do hardware/base).',
                    '<strong>Comunicação:</strong> avisar operadores que a importação travará o BPA temporariamente.'
                )
                backup = @(
                    '<strong>Backup da base de dados atual</strong> (BPA: <code>Operação → Backup/Restauração da Base</code> → arquivo <code>.fbk</code> com competência no nome; SIA: conforme manual do SIA).',
                    '<strong>Backup da pasta de instalação do BPA/SIA</strong> (cópia completa).',
                    '<strong>Confirmar SHA-256</strong> do <code>BDSIA202611a.exe</code> (ver seção "Identificação do arquivo").',
                    '<strong>Fechar BPA/SIA</strong> em todas as estações durante a importação.',
                    '<strong>Verificar competência</strong> configurada no BPA/SIA (deve ser 11/2026 para este BDSIA).'
                )
                perigo = '<strong>NUNCA</strong> importe tabelas com usuários logados no sistema. Risco de inconsistência de dicionário de dados e corrupção de índices.'
            }
            '4' = @{
                titulo = 'Extração do BDSIA (passo a passo)'
                intro = 'O BDSIA é um <strong>autoextrator 7-Zip SFX</strong>. Ao executar, abre janela de extração padrão do 7-Zip.'
                passos = @(
                    @('Baixar o arquivo oficial', 'Acesse <a href="https://sia.datasus.gov.br/versao/listar_ftp_sia.php" target="_blank" rel="noopener">sia.datasus.gov.br/versao/listar_ftp_sia.php</a> → localize <code>BDSIA202611a.exe</code> (12/11/2026, 9,7 MB) → salve em pasta conhecida (ex.: <code>C:\Instaladores\BDSIA\</code>).'),
                    @('Validar integridade', '<pre class="mono"><code>Get-FileHash -Algorithm SHA256 "C:\Instaladores\BDSIA\BDSIA202611a.exe"\n# Esperado: 32A7ABF953B18E9CC26817E65C2F8C4D7D8CE9CAA0A112141CE252ACD5B3FAB2</code></pre>'),
                    @('Criar pasta de extração dedicada', 'Ex.: <code>C:\BDSIA\202611a\</code> — <strong>não</strong> extraia dentro da pasta do BPA/SIA. Use pasta limpa por competência.'),
                    @('Executar o BDSIA como Administrador', 'Botão direito em <code>BDSIA202611a.exe</code> → <strong>Executar como administrador</strong>.'),
                    @('Na janela "Extract" / "7-Zip SFX"', '<strong>Destination / Destino:</strong> informe a pasta criada no passo 3 (<code>C:\BDSIA\202611a\</code>).<br>Clique em <strong>Unzip</strong> / <strong>Extract</strong> / <strong>OK</strong>.<br>A janela fecha automaticamente ao terminar.'),
                    @('Verificar conteúdo extraído', 'Abra <code>C:\BDSIA\202611a\</code>. Deve conter dezenas de arquivos:<br>• <code>TAB_*.DBF</code>, <code>TAB_*.FPT</code>, <code>TAB_*.CDX</code> (tabelas SIGTAP: procedimentos, valores, etc.)<br>• <code>CID*.DBF</code>, <code>CBO*.DBF</code>, <code>MUN*.DBF</code>, <code>FIN*.DBF</code>, <code>EQP*.DBF</code>, etc.<br>• Arquivos <code>.C</code> (controle de versão/competência)<br>• <code>LEIAME.txt</code> ou <code>LERNOTAS.TXT</code> (se incluído)<br><strong>Se a pasta estiver vazia ou com poucos arquivos → extração falhou → repita.</strong>'),
                    @('Guardar a pasta de extração', 'Mantenha <code>C:\BDSIA\202611a\</code> até confirmar importação bem-sucedida e processamento da competência no SIA. Após isso, pode arquivar/mover para backup.')
                )
                dica = 'O arquivo <code>BDNOTAS.TXT</code> incluído no BDSIA contém o histórico de versões e notas de alteração do DATASUS. Consulte-o para saber o que mudou nesta competência.'
            }
            '5' = @{
                titulo = 'Importação no BPA Magnético (passo a passo)'
                precondicao = 'BPA instalado, Firebird rodando, base aberta, competência 11/2026 configurada.'
                passos = @(
                    @('Fechar BPA em todas as estações', 'Verificar Gerenciador de Tarefas → <code>bpamag.exe</code>.'),
                    @('Abrir BPA na estação que fará a importação', 'Login com usuário administrador/operador com permissão de importação.'),
                    @('Menu Operação → Importar Tabelas Nacionais do KIT BPA', 'Abre tela "Importar Tabelas Nacionais do KIT BPA".'),
                    @('Selecionar pasta de extração', 'Clique no botão de pasta / "..." → navegue até <code>C:\BDSIA\202611a\</code> (pasta onde extraiu no passo 6 da extração).<br><strong>Importante:</strong> aponte para a pasta <strong>raiz da extração</strong>, não para subpastas.'),
                    @('Clicar em "Importar"', 'Processo inicia: lê arquivos <code>.DBF</code>/<code>.TAB</code>/<code>.C</code>, atualiza tabelas internas do BPA.<br><strong>Pode levar vários minutos</strong> (barra de progresso / mensagens na tela).<br><strong>Não feche</strong> nem clique em "Cancelar" durante o processo.'),
                    @('Aguardar conclusão', 'Mensagem "Importação concluída com sucesso" ou similar → Clique <strong>OK</strong>.'),
                    @('Verificar versão do KIT no rodapé do BPA', 'Rodapé deve mostrar: <code>202611a</code> (ano/mês/letra do BDSIA importado). Se mostrar versão anterior → importação não aplicou / pasta errada / arquivos incompletos.'),
                    @('Executar Consistência (obrigatório após importação)', 'Menu <strong>Operação → Consistência</strong> → <strong>Consistir</strong> → aguarde "Consistência Concluída" → <strong>OK</strong>.'),
                    @('Teste de digitação', '<code>Ctrl+C</code> (BPA-C) ou <code>Ctrl+I</code> (BPA-I) → Incluir → digite procedimento conhecido → verifique se CBO, valores, CID aparecem corretamente.<br>Se der erro "Procedimento não encontrado" ou valores zerados → reimporte.'),
                    @('Gerar Backup pós-importação', 'Menu <strong>Operação → Backup/Restauração da Base</strong> → nomear ex.: <code>bpa_pos_bdsia_202611.fbk</code> → <strong>OK</strong>.')
                )
                aviso = 'A importação <strong>não apaga dados de produção</strong> (atendimentos, pacientes), apenas atualiza as tabelas de domínio (procedimentos, CID, CEP, faixas, etc.).'
            }
            '6' = @{
                titulo = 'Importação no SIA (Sistema de Informações Ambulatoriais)'
                referencia = 'Conforme <strong>Manual de Instalação SIA/SUS</strong> (DATASUS, 2019/2024) e <strong>Passo a passo instalador SIA</strong> (maio/2024). O SIA processa remessas dos municípios/estados e usa as mesmas tabelas do BDSIA.'
                passos = @(
                    @('Fechar SIA', 'Em todas as estações.'),
                    @('Executar o BDSIA no servidor/estação do SIA', 'Mesmo arquivo <code>BDSIA202611a.exe</code> → Extrair em pasta dedicada (ex.: <code>C:\SIA\BDSIA\202611a\</code>).'),
                    @('No SIA: acessar rotina de Atualização de Tabelas / Importação do BDSIA', 'Caminho exato depende da versão do SIA instalada (ver manual <code>Passo_a_passo_instalador_SIA.pdf</code> ou <code>Manual-Instalacao-SIA-2019.pdf</code> no FTP DATASUS).<br>Geralmente: Menu <strong>Arquivo / Utilitários → Atualizar Tabelas</strong> → apontar para pasta de extração → <strong>Processar</strong>.'),
                    @('Aguardar processamento', 'Pode ser mais demorado que no BPA (volume maior de dados).'),
                    @('Verificar log de importação', 'O SIA gera relatório/log de tabelas atualizadas. Confira se há erros.'),
                    @('Reprocessar competências afetadas (se orientado pela nota técnica do DATASUS)', 'Ex.: reprocessamento de competências 03/2026 e 04/2026 com versões específicas do SIA e BDSIA correspondentes (conforme informes DATASUS).')
                )
                refs = @(
                    '<code>ftp://arpoador.datasus.gov.br/siasus/Documentos/sia/Passo_a_passo_instalador_SIA.pdf</code> (20/05/2024, 381 KB)',
                    '<code>ftp://arpoador.datasus.gov.br/siasus/Documentos/sia/Manual-Instalacao-SIA-2019.pdf</code> (12/12/2019, 3,5 MB)'
                )
            }
            '7' = @{
                titulo = 'Atualização de BDSIA (nova revisão da mesma competência)'
                intro = 'O DATASUS pode liberar revisões <code>b</code>, <code>c</code>, <code>d</code>... para a mesma competência (ex.: <code>BDSIA202611b.exe</code>, <code>BDSIA202611c.exe</code>).'
                passos = @(
                    @('Baixar a nova revisão', 'Do portal/FTP.'),
                    @('Validar SHA-256', 'Novo hash — conferir no portal ou calcular após download.'),
                    @('Extrair em pasta NOVA', 'Ex.: <code>C:\BDSIA\202611b\</code> — <strong>não sobrescreva</strong> a pasta da revisão anterior até confirmar.'),
                    @('Importar no BPA/SIA', 'Apontando para a <strong>nova pasta</strong>.'),
                    @('Consistir base (BPA) / Verificar log (SIA)', ''),
                    @('Testar digitação / processamento', ''),
                    @('Se OK: arquivar pasta anterior. Se falhar: reimportar a anterior e acionar suporte.', '')
                )
            }
            '8' = @{
                titulo = 'Validação pós-importação'
                tabela = @(
                    @('1', 'Rodapé do BPA atualizado', 'Abrir BPA → rodapé', 'Mostra <code>202611a</code> (ou revisão importada)'),
                    @('2', 'Procedimentos carregados', '<code>Ctrl+C</code> → Incluir → digite código de procedimento da competência', 'Descrição, CBO, valor, financiamento aparecem'),
                    @('3', 'CID-10 atualizado', '<code>Ctrl+I</code> → aba Procedimento → campo CID → F1', 'Tabela CID abre com códigos vigentes'),
                    @('4', 'CBO atualizado', 'Campo CBO → F1', 'Lista CBOs vigentes'),
                    @('5', 'Municípios/UF', 'Cadastro paciente → CEP → preenche município', 'Municípios corretos (incluindo novos)'),
                    @('6', 'Financiamento (PAB/MAC/FAEC)', 'Digitação → campo financiamento', 'Opções corretas para procedimentos'),
                    @('7', 'Equipes (se importado)', 'Menu Operação → Importar Equipe → BPA-I → campo Equipe', 'Equipes do CNES listadas'),
                    @('8', 'Consistência sem erros', 'Operação → Consistência → Consistir', '"Consistência Concluída"'),
                    @('9', 'Backup gerado', 'Operação → Backup → arquivo <code>.fbk</code>', 'Arquivo criado com tamanho > 0'),
                    @('10', 'Exportação teste', 'Exportação → gerar remessa teste', 'Arquivo gerado sem erros de tabela')
                )
                assinatura = $true
            }
            '9' = @{
                titulo = 'Como reverter (rollback)'
                tabela = @(
                    @('<strong>Importação travou / erro crítico</strong>', '1. Fechar BPA/SIA à força (Gerenciador de Tarefas).<br>2. Restaurar base de dados do <strong>backup pré-importação</strong> (<code>.fbk</code> via <code>gbak -c</code> ou BPA <code>Operação → Restauração</code>).<br>3. Reabrir BPA/SIA → validar.'),
                    @('<strong>Tabelas incorretas / valores zerados após importação</strong>', '1. Restaurar base do backup pré-importação.<br>2. Reextrair BDSIA (confira pasta/arquivos).<br>3. Reimportar.<br>4. Se persistir: acionar suporte DATASUS — pode ser BDSIA com defeito (revisão posterior corrigirá).'),
                    @('<strong>Importou BDSIA de competência errada</strong>', '1. Restaurar base do backup pré-importação.<br>2. Corrigir competência no BPA (<code>Operação → Alterar Competência</code>).<br>3. Importar BDSIA correto.'),
                    @('<strong>SIA: reprocessamento necessário</strong>', 'Seguir orientação de nota técnica DATASUS (ex.: usar versão específica do SIA + BDSIA específico para reprocessar competências passadas). <strong>Não faça por conta própria.</strong>')
                )
                perigo = '<strong>Rollback de base APAGA dados digitados após o backup.</strong> Só execute se houver backup válido. Registre o que será perdido.'
            }
            '10' = @{
                titulo = 'Solução de problemas'
                tabela = @(
                    @('BDSIA executa mas pasta de extração fica vazia', 'Antivírus bloqueou extração / download corrompido / não é Admin', '1. Desativar AV temporário / adicionar exceção. 2. Rebaixar + conferir SHA-256. 3. Executar como Administrador.'),
                    @('"Arquivo não encontrado" / "Pasta inválida" na importação BPA', 'Apontou para pasta errada / extração incompleta / arquivos com atributo somente leitura', '1. Verificar se pasta tem arquivos <code>.DBF</code>, <code>.TAB</code>, <code>.C</code>. 2. Remover atributo "Somente leitura" (<code>attrib -r /s /d</code>). 3. Reextrair em pasta nova.'),
                    @('Importação no BPA roda mas rodapé não atualiza (continua versão antiga)', 'Importou pasta errada / BDSIA de outra competência / base não foi atualizada (erro silencioso)', '1. Verificar log/mensagens durante importação. 2. <code>Operação → Consistência</code>. 3. Reimportar conferindo pasta. 4. Se persistir: restaurar backup + reimportar.'),
                    @('Erro "Procedimento não encontrado" para códigos novos', 'BDSIA não importado / competência errada / BPA não reiniciou após importação', '1. Fechar e reabrir BPA. 2. Verificar rodapé = competência do BDSIA. 3. Reimportar.'),
                    @('Valores de procedimento zerados / financiamento errado', 'Tabela de valores (<code>TAB_VALORES</code> / <code>TAB_FINANC</code>) não importou / BDSIA incompleto', '1. Verificar se arquivos <code>VAL*.DBF</code>, <code>FIN*.DBF</code> existem na pasta extraída. 2. Reextrair + reimportar. 3. Verificar nota técnica DATASUS para a competência.'),
                    @('SIA: erro ao processar remessa após BDSIA', 'Competência do SIA difere do BDSIA / versão do SIA incompatível / tabelas não importadas no SIA', '1. Verificar versão do SIA (rodapé) vs. nota técnica. 2. Reimportar BDSIA no SIA. 3. Reprocessar conforme orientação DATASUS.'),
                    @('"Versão mínima do SIA não atendida"', 'SIA desatualizado / BDSIA de competência futura / configuração de competência errada', '1. Atualizar SIA (<code>SIA0610.exe</code> ou versão vigente no FTP). 2. Ajustar competência. 3. Importar BDSIA correto.'),
                    @('Lentidão extrema na importação', 'Disco lento (HDD) / base grande / Firebird mal configurado / índices fragmentados', '1. Backup + Restore (<code>gbak -b</code> + <code>gbak -c</code>) antes de importar. 2. <code>firebird.conf</code>: <code>DefaultDbCachePages = 8192</code> (ajustar p/ RAM). 3. SSD recomendado para servidor.')
                )
            }
            '11' = @{
                titulo = 'Checklist final'
                ext = @(
                    '<code>BDSIA202611a.exe</code> baixado do portal/FTP oficial',
                    'SHA-256 conferido: <code class="mono">32A7ABF953B18E9CC26817E65C2F8C4D7D8CE9CAA0A112141CE252ACD5B3FAB2</code>',
                    'Extraído como Administrador em pasta dedicada (ex.: <code>C:\BDSIA\202611a\</code>)',
                    'Pasta contém dezenas de arquivos <code>.DBF</code>, <code>.TAB</code>, <code>.C</code>, etc.'
                )
                bpa = @(
                    'Backup da base <strong>antes</strong> (<code>.fbk</code> + cópia pasta)',
                    'BPA fechado em todas as estações',
                    'Competência 11/2026 configurada no BPA',
                    'Menu Operação → Importar Tabelas Nacionais → pasta de extração → Importar',
                    'Aguardou conclusão sem cancelar',
                    'Rodapé atualizado para <code>202611a</code>',
                    'Consistência executada (Operação → Consistência)',
                    'Teste de digitação BPA-C e BPA-I OK',
                    'Backup <strong>após</strong> importação gerado'
                )
                sia = @(
                    'SIA fechado',
                    'BDSIA extraído no servidor/estação do SIA',
                    'Rotina de atualização de tabelas do SIA executada apontando para pasta',
                    'Log de importação verificado (sem erros críticos)',
                    'Reprocessamento de competências (se orientado por nota técnica)'
                )
                doc = @(
                    'Data, hash, revisão, responsável registrados em planilha de controle',
                    'Pasta de extração arquivada (manter até encerramento da competência no SIA)'
                )
                nota = 'O checklist pode ser impresso e assinado. Em caso de item não aplicável, registre a justificativa no campo de observações.'
            }
            '12' = @{
                titulo = 'Suporte'
                tabela = @(
                    @('<strong>Portal do SIA (oficial)</strong>', '<a href="https://sia.datasus.gov.br" target="_blank" rel="noopener">sia.datasus.gov.br</a> → Versões → SIA → BDSIA / Documentos'),
                    @('<strong>FTP DATASUS (arquivos oficiais)</strong>', '<code>ftp://arpoador.datasus.gov.br/siasus/sia/</code> — lista histórica completa de BDSIA'),
                    @('<strong>Manual Instalação SIA 2019 (PDF)</strong>', '<code>ftp://arpoador.datasus.gov.br/siasus/Documentos/sia/Manual-Instalacao-SIA-2019.pdf</code>'),
                    @('<strong>Passo a passo Instalador SIA (PDF, 2024)</strong>', '<code>ftp://arpoador.datasus.gov.br/siasus/Documentos/sia/Passo_a_passo_instalador_SIA.pdf</code>'),
                    @('<strong>Manual Operacional SIA v2 (PDF)</strong>', '<code>ftp://arpoador.datasus.gov.br/siasus/Documentos/sia/Manual_Operacional_SIA_v2.pdf</code>'),
                    @('<strong>Wiki DATASUS / Portal SIA</strong>', '<a href="https://wiki.saude.gov.br/sia/index.php/Portal_do_SIA" target="_blank" rel="noopener">wiki.saude.gov.br/sia/index.php/Portal_do_SIA</a>'),
                    @('<strong>Suporte SEMUSA (interno)</strong>', 'Ramal / e-mail / sistema de chamados — <strong>registre número do chamado</strong>'),
                    @('<strong>Notas técnicas / Informes DATASUS</strong>', 'Acompanhar <code>cnes2.datasus.gov.br</code> e comunicados no Portal SIA para reprocessamentos/versões mínimas')
                )
                dica = '<strong>Antes de abrir chamado:</strong> tenha — competência, revisão do BDSIA (a/b/c...), hash do arquivo, versão do BPA/SIA, versão do Firebird, print do erro, log de importação, backup disponível (sim/não).'
                historico = @(
                    @('1.0', '08/12/2026', 'SEMUSA — Suporte BPA', 'Criação inicial baseada em fontes oficiais DATASUS (Portal SIA, FTP, manuais PDF, wiki).'),
                    @('—', '—', '[Preencher]', '[Preencher na próxima revisão]')
                )
            }
        }
    }
    @{
        id = 'firebird'
        pasta = 'firebird'
        arquivo = 'manual-firebird.html'
        pdf = 'manual-firebird.pdf'
        titulo = 'Firebird para Windows (setup_fire_windows_10.exe)'
        tituloCurto = 'Firebird SQL Server'
        codigo = 'MAN-FIREBIRD-001'
        arquivoInstalador = 'setup_fire_windows_10.exe'
        tamanho = '2.865.169 bytes (~2,7 MB)'
        sha256 = '5D942F12CA5A9296A6C603498D79B0472F034CB90D3A32418CF4D7C2343A230D'
        tipoEmpacotamento = 'Windows Executable Installer (NSIS/InnoSetup — confirmar na execução)'
        versaoRecurso = 'Não identificado em strings'
        fonteOficial = 'firebirdsql.org/en/server-packages/ • GitHub Releases'
        dependencia = 'Obrigatório para BPA Magnético e SIA/SUS — porta 3050/TCP'
        publico = 'Técnicos de TI, DBAs, analistas de infraestrutura, suporte de sistemas DATASUS.'
        alertaCritico = 'Instaladores oficiais Firebird 3.0.14 (abr/2026) são ~7 MB (Win32) e ~10 MB (x64). Firebird 2.5.9 é ~7 MB. Este arquivo de <strong>~2,7 MB</strong> <strong>pode ser</strong>: (a) versão antiga (Firebird 2.0/2.1), (b) instalador mínimo/customizado, (c) apenas cliente (<code>fbclient.dll</code> + ferramentas), (d) corrompido/incompleto. <strong>Valide a versão instalada (<code>isql -z</code>) antes de usar em produção.'
        paginas = 14
        secoes = @{
            '1' = @{
                titulo = 'Sobre este manual'
                conteudo = 'Este documento descreve os procedimentos para instalação limpa, atualização e configuração do <strong>Firebird SQL Server</strong> no Windows 10/11/Server utilizando o arquivo <strong><code>setup_fire_windows_10.exe</code></strong>, instalador oficial do Firebird para ambiente Windows.'
                extra = 'O Firebird é o <strong>SGBD (Sistema de Gerenciamento de Banco de Dados)</strong> obrigatório para o funcionamento do <strong>BPA Magnético</strong> e do <strong>SIA/SUS</strong>. O BPA e o SIA <strong>não funcionam sem Firebird</strong> instalado, configurado e rodando como serviço na porta padrão <strong>3050/TCP</strong>.'
                publico = 'Público-alvo: técnicos de TI, DBAs, analistas de infraestrutura, suporte de sistemas DATASUS.'
                alerta = 'Os binários do DATASUS/fornecedores <strong>não são assinados digitalmente</strong>. Antes de executar:<ol><li>Confira a origem (Firebird oficial: <a href="https://firebirdsql.org/en/server-packages/" target="_blank" rel="noopener">firebirdsql.org/en/server-packages/</a> ou GitHub Releases; DATASUS: portal/FTP oficial).</li><li>Verifique o <strong>SHA-256</strong> do arquivo contra valor conhecido/confiável.</li><li>Execute como <strong>Administrador</strong> (obrigatório para instalação de serviço Windows).</li><li><strong>Este arquivo específico (<code>setup_fire_windows_10.exe</code>, 2.865.169 bytes) tem tamanho inferior aos instaladores oficiais atuais.</strong> Pode ser versão anterior, build customizada ou empacotamento diferente. <strong>Confirme a versão real após instalação</strong> (<code>isql -z</code> ou <code>firebird.exe -z</code>).</li></ol>'
            }
            '2' = @{
                titulo = 'Identificação do arquivo'
                tabela = @(
                    @('Nome do arquivo', '<code>setup_fire_windows_10.exe</code>'),
                    @('Descrição', 'Instalador oficial do Firebird para Windows 10 (nome genérico)'),
                    @('Tamanho confirmado', '2.865.169 bytes (≈ 2,7 MB)'),
                    @('SHA-256', '<code class="mono">5D942F12CA5A9296A6C603498D79B0472F034CB90D3A32418CF4D7C2343A230D</code>'),
                    @('Tipo de instalador', 'Windows Executable Installer (NSIS/InnoSetup — confirmar na execução)'),
                    @('Arquitetura provável', '32-bit (Win32) — roda em WoW64 no Windows 64-bit'),
                    @('Versão Firebird estimada', '2.5.x ou 3.0.x inicial — <strong>confirmar com <code>isql -z</code> após instalar</strong>'),
                    @('Fonte oficial Firebird', '<a href="https://firebirdsql.org/en/server-packages/" target="_blank" rel="noopener">firebirdsql.org/en/server-packages/</a> · <a href="https://github.com/FirebirdSQL/firebird/releases" target="_blank" rel="noopener">GitHub Releases</a>'),
                    @('Fonte DATASUS (manual legado)', '<code>ftp://arpoador.datasus.gov.br/siasus/Documentos/Manual_Instalacao_FIREBIRD_Win7.pdf</code>')
                )
                alertaCritico = 'Instaladores oficiais Firebird 3.0.14 (abr/2026) são ~7 MB (Win32) e ~10 MB (x64). Firebird 2.5.9 é ~7 MB. Este arquivo de <strong>~2,7 MB</strong> <strong>pode ser</strong>: (a) versão antiga (Firebird 2.0/2.1), (b) instalador mínimo/customizado, (c) apenas cliente (<code>fbclient.dll</code> + ferramentas), (d) corrompido/incompleto. <strong>Valide a versão instalada (<code>isql -z</code>) antes de usar em produção.'
            }
            '3' = @{
                titulo = 'Antes de começar'
                prereqs = @(
                    @('Sistema Operacional', 'Windows 10/11 (64-bit), Windows Server 2016/2019/2022. Firebird 3.0+ requer Windows 7 SP1+.'),
                    @('Arquitetura', '64-bit OS recomendado. Firebird 32-bit roda via WoW64; Firebird 64-bit nativo em x64.'),
                    @('Permissões', '<strong>Administrador local</strong> obrigatório (instala serviço Windows, escreve em <code>Program Files</code>, registra firewall).'),
                    @('Porta 3050/TCP', 'Deve estar livre. Verifique: <code>netstat -an | findstr 3050</code>. Se ocupada, identifique processo (<code>tasklist /fi "PID eq &lt;PID&gt;"</code>).'),
                    @('Firewall / Antivírus', 'Liberar porta 3050 TCP (entrada) para conexões remotas. Adicionar exceção para pasta do Firebird (<code>C:\Program Files\Firebird\Firebird_3_0</code> ou similar) no AV.'),
                    @('Visual C++ Redistributable', 'VC++ 2015–2022 (x86 e x64) — o instalador costuma incluir, mas mantenha atualizado.'),
                    @('Espaço em disco', 'Mínimo 500 MB em <code>C:\</code> (instalação + bases + logs + backups temporários).'),
                    @('Remoção de versões antigas', '<strong>Altamente recomendado</strong> desinstalar Firebird/InterBase anteriores completamente antes de instalar nova versão (evita conflitos de <code>gds32.dll</code>, <code>fbclient.dll</code>, serviço, porta, registry).')
                )
                compat = @(
                    @('<strong>BPA Magnético</strong>', '2.5.x', '3.0.x (Superserver)', 'BPA é aplicação 32-bit Delphi; usa <code>fbclient.dll</code> 32-bit. Firebird 64-bit serve cliente 32-bit via WoW64.'),
                    @('<strong>SIA/SUS</strong>', '2.5.x', '3.0.x', 'Mesmo do BPA.'),
                    @('<strong>Bases existentes</strong>', '—', '—', '<strong>Firebird 3 NÃO abre bases criadas no Firebird 2.5 ou anterior.</strong> Exige <strong>backup no 2.5 (<code>gbak -b</code>) + restore no 3.0 (<code>gbak -c</code>)</strong>. Planeje migração.')
                )
                janela = @(
                    '<strong>Horário:</strong> fora de expediente (bases paradas, nenhum usuário conectado).',
                    '<strong>Duração:</strong> 15–30 min (instalação limpa) + tempo de backup/restore se migração de versão.',
                    '<strong>Comunicação:</strong> avisar operadores BPA/SIA, equipe de faturamento, TI rede.'
                )
                backup = @(
                    '<strong>Ponto de restauração do Windows</strong> criado (<code>SystemPropertiesProtection.exe</code> → Criar).',
                    '<strong>Backup de TODAS as bases de dados</strong> (<code>.fdb</code> / <code>.gdb</code> / <code>.bdg</code>) via <code>gbak</code>:<br><pre class="mono"><code>REM Exemplo para cada base (ajuste caminhos, usuário, senha)\ngbak -b -v -user SYSDBA -pass masterkey localhost:C:\Dados\BPA\bpamag.bdg C:\Backup\bpamag_20261208.fbk\ngbak -b -v -user SYSDBA -pass masterkey localhost:C:\Dados\SIA\sia.fdb C:\Backup\sia_20261208.fbk</code></pre>',
                    '<strong>Backup da pasta de instalação atual do Firebird</strong> (se houver): <code>C:\Program Files\Firebird\Firebird_&lt;versão&gt;</code> → <code>C:\Backup\Firebird_&lt;versão&gt;_&lt;data&gt;</code>.',
                    '<strong>Exportar configurações atuais</strong> (<code>firebird.conf</code>, <code>databases.conf</code>, <code>aliases.conf</code> se existirem) → copiar para backup.',
                    '<strong>Anotar senha do SYSDBA</strong> atual (padrão <code>masterkey</code> ou personalizada). Se desconhecida, veja "Recuperação de senha SYSDBA" na seção "Solução de problemas".',
                    '<strong>Confirmar SHA-256</strong> do <code>setup_fire_windows_10.exe</code>.',
                    '<strong>Parar serviços dependentes</strong> (BPA, SIA, aplicações que usam Firebird) → fechar todas as conexões.',
                    '<strong>Parar serviço Firebird atual</strong> (se houver): <code>net stop "Firebird Guardian"</code> → <code>net stop "Firebird Server"</code> (ou nome do serviço personalizado).'
                )
                perigo = '<strong>NUNCA</strong> instale/atualize Firebird com bases ativas ou usuários conectados. Risco de corrupção irreversível.'
            }
            '4' = @{
                titulo = 'Instalação limpa (passo a passo)'
                contexto = 'Máquina <strong>sem</strong> Firebird anterior, ou após remoção completa de versão antiga.'
                passosHash = 'Validar hash<br><pre class="mono"><code>Get-FileHash -Algorithm SHA256 "C:\Instaladores\Firebird\setup_fire_windows_10.exe"\n# Esperado: 5D942F12CA5A9296A6C603498D79B0472F034CB90D3A32418CF4D7C2343A230D</code></pre><p class="small"><strong>Se o hash NÃO conferir:</strong> não execute. Rebaixe da fonte oficial.</p>'
                passos = @(
                    @('Executar como Administrador', 'Botão direito em <code>setup_fire_windows_10.exe</code> → <strong>Executar como administrador</strong>.'),
                    @('Assistente de instalação', 'Telas típicas do instalador Firebird NSIS'),
                    @('Tabela assistente', @(
                        @('Welcome / Boas-vindas', 'Next / Avançar', '—'),
                        @('License Agreement', '"I accept the agreement" / "Aceito o contrato"', 'Licença IPL/IDPL'),
                        @('Destination Folder', 'Manter padrão: <code>C:\Program Files\Firebird\Firebird_3_0</code> (ou <code>Firebird_2_5</code>)', '<strong>Não use pasta com acentos/espaços</strong>. Em Windows 64-bit, 32-bit vai para <code>Program Files (x86)</code> automaticamente.'),
                        @('Select Components', '<strong>Full / Completo</strong> (Server + Client + Tools)', 'Para servidor BPA/SIA: <strong>marque Server Components</strong>. Para estação só cliente: desmarque Server, marque apenas Client.'),
                        @('Server Mode (se Firebird 3.0+)', '<strong>Superserver</strong> (padrão/recomendado para BPA/SIA)', 'Superserver = 1 processo, cache compartilhado, SMP nativo no FB 3.0+. Classic/SuperClassic só se houver necessidade específica.'),
                        @('Additional Tasks', '✅ <strong>Run as a Service</strong> (Executar como serviço) — <strong>OBRIGATÓRIO</strong><br>✅ <strong>Start Firebird automatically</strong> (Iniciar automaticamente)<br>✅ Create Start Menu shortcuts<br>☐ Use the Guardian (opcional; Windows já monitora serviços)<br>☐ Copy Firebird client library to <code>&lt;system&gt;</code> folder (deixe marcado para compatibilidade)', '<strong>Não marque "Run as Application"</strong> exceto para testes isolados.'),
                        @('SYSDBA Password', '<strong>Defina senha forte</strong> (ex.: <code>Zis4_viZuna83YoYo</code>) — <strong>NÃO deixe <code>masterkey</code></strong>', 'Anote em local seguro (cofre de senhas). Se deixar vazio, alguns instaladores geram senha aleatória e salvam em <code>SYSDBA.password</code> na pasta de instalação.'),
                        @('Install', 'Install / Instalar', 'Aguarde conclusão.'),
                        @('Finish', '☐ "Start Firebird Server now" (já inicia como serviço) → Finish', 'Verifique serviço no passo 4.4.')
                    )),
                    @('Pós-instalação imediata', ''),
                    @('Passos pós', @(
                        @('Verificar serviços (<code>services.msc</code>)', '<code>Firebird Guardian</code> → Iniciado / Automático<br><code>Firebird Server</code> (<code>FirebirdServerDefaultInstance</code> ou similar) → Iniciado / Automático'),
                        @('Testar conexão local', '<pre class="mono"><code>cd "C:\Program Files\Firebird\Firebird_3_0\bin"  (ou pasta de instalação)\nisql -user SYSDBA -pass \'SUA_SENHA\' -z</code></pre><p>Deve mostrar versão do Firebird, arquitetura, protocolo XNET/TCP, e conectar sem erros.</p>'),
                        @('Testar porta 3050', '<pre class="mono"><code>netstat -an | findstr 3050\n# Deve mostrar: TCP 0.0.0.0:3050 0.0.0.0:0 LISTENING\ntelnet localhost 3050  (deve conectar e mostrar banner Firebird)</code></pre>'),
                        @('Alterar senha SYSDBA', '<pre class="mono"><code>-- No isql conectado:\nALTER USER SYSDBA SET PASSWORD \'NovaSenhaForte123!\';</code></pre>'),
                        @('Configurar <code>firebird.conf</code>', '<pre class="mono"><code># Descomente e ajuste:\nDefaultDbCachePages = 8192        # 8k páginas ≈ 64 MB cache (ajuste p/ RAM disponível)\nMaxUnflushedWrites = 100\nForcedWrites = 1                  # SEMPRE 1 (segurança) — nunca 0 em produção\nRemoteBindAddress = 0.0.0.0       # Aceita conexões remotas (se servidor de rede)\nWireCrypt = Enabled               # Criptografia de rede (Firebird 3+)\nAuthServer = Srp, Win_Sspi        # Autenticação segura + Windows SSPI</code></pre><p>Após alterar: reiniciar serviço (<code>net stop "Firebird Server" && net start "Firebird Server"</code>).</p>'),
                        @('Firewall do Windows', '<pre class="mono"><code>New-NetFirewallRule -DisplayName "Firebird 3050 TCP" -Direction Inbound -Protocol TCP -LocalPort 3050 -Action Allow -Profile Domain,Private</code></pre>')
                    )),
                    @('Criar base de dados do BPA/SIA', '<strong>Pelo BPA:</strong> siga Manual 01 (primeira execução → "Novo" → define pasta da base).<br><strong>Pelo SIA:</strong> conforme manual do SIA.<br><strong>Manualmente (<code>isql</code>):</strong><pre class="mono"><code>CREATE DATABASE \'C:\DATASUS\BPA\bpamag.fdb\' USER \'SYSDBA\' PASSWORD \'sua_senha\' PAGE_SIZE 8192 DEFAULT CHARACTER SET WIN1252;</code></pre>')
                )
                dica = 'Use Firebird 64-bit no servidor (melhor uso de RAM > 4 GB). Cliente BPA 32-bit conecta via <code>fbclient.dll</code> 32-bit (WoW64).'
            }
            '5' = @{
                titulo = 'Atualização / Migração de versão'
                patch = @(
                    'Backup completo de todas as bases (<code>.fbk</code> via <code>gbak -b</code>).',
                    'Backup da pasta de instalação (<code>C:\Program Files\Firebird\Firebird_3_0</code>).',
                    'Parar serviços: <code>net stop "Firebird Guardian" && net stop "Firebird Server"</code>.',
                    'Executar novo instalador como Administrador → <strong>mesma pasta de destino</strong> → componentes iguais → <strong>senha SYSDBA igual</strong> (ou o instalador detecta e preserva).',
                    'Verificar <code>firebird.conf</code> / <code>databases.conf</code> — o instalador pode sobrescrever; reaplique ajustes personalizados do backup.',
                    'Iniciar serviços → testar <code>isql -z</code> → testar conexão BPA/SIA.'
                )
                migracao = '<strong>Firebird NÃO abre bases de versões anteriores.</strong> O formato de página (ODS) muda. <strong>Obrigatório:</strong> backup no antigo + restore no novo.'
                proc25to30 = @(
                    @('No Firebird 2.5 (antigo): backup', '<pre class="mono"><code># Para cada base:\ngbak -b -v -user SYSDBA -pass masterkey localhost:C:\Dados\BPA\bpamag.fdb C:\Backup\bpamag_fb25_20261208.fbk\ngbak -b -v -user SYSDBA -pass masterkey localhost:C:\Dados\SIA\sia.fdb C:\Backup\sia_fb25_20261208.fbk\n# Backup do security2.fdb (usuários):\ngbak -b -v -user SYSDBA -pass masterkey localhost:C:\Program Files\Firebird\Firebird_2_5\security2.fdb C:\Backup\security2_fb25_20261208.fbk</code></pre>'),
                    @('Desinstalar Firebird 2.5', 'Painel de Controle → Programas → Firebird 2.5 → Desinstalar.<br><strong>Ou</strong> instalar 3.0 em pasta diferente + porta diferente (múltiplos servidores — avançado).'),
                    @('Instalar Firebird 3.0', 'Passos da "Instalação limpa" acima (seção 4).'),
                    @('No Firebird 3.0 (novo): restore', '<pre class="mono"><code># Restaurar bases (cria novo arquivo .fdb com ODS 12.x):\ngbak -c -v -user SYSDBA -pass \'nova_senha\' C:\Backup\bpamag_fb25_20261208.fbk localhost:C:\Dados\BPA\bpamag.fdb\ngbak -c -v -user SYSDBA -pass \'nova_senha\' C:\Backup\sia_fb25_20261208.fbk localhost:C:\Dados\SIA\sia.fdb\n\n# Atualizar security database (usuários/permissões):\n# Firebird 3 usa security3.fdb. Script oficial:\nisql -user SYSDBA -pass \'nova_senha\' -i "C:\Program Files\Firebird\Firebird_3_0\misc\upgrade\security\security_database.sql" localhost:security3.fdb\n# Ou recriar usuários manualmente via CREATE/ALTER USER.</code></pre>'),
                    @('Testar BPA/SIA', 'Ajustar <code>databases.conf</code> (aliases) se caminhos mudaram.'),
                    @('Atualizar string de conexão nas estações cliente', 'Se IP/porta/alias mudaram.')
                )
                fb45 = @(
                    'Mesmo procedimento: <strong>backup no 3.0 (<code>gbak -b</code>) → restore no 4.0/5.0 (<code>gbak -c</code>)</strong>.',
                    'Verifique <em>Release Notes</em> da versão alvo para <em>Compatibility Issues</em> (ex.: mudanças em <code>RDB$ADMIN</code>, plugins de autenticação, parâmetros <code>firebird.conf</code>).',
                    'Firebird 4.0/5.0: ODS 13/14 — <strong>incompatível com ODS 12 (FB 3.0)</strong>.'
                )
            }
            '6' = @{
                titulo = 'Validação pós-instalação'
                tabela = @(
                    @('1', 'Serviços rodando', '<code>services.msc</code> → Firebird Guardian / Server = "Em execução", Tipo "Automático"', 'Sim'),
                    @('2', 'Porta 3050 ouvindo', '<code>netstat -an | findstr 3050</code>', '<code>TCP 0.0.0.0:3050 LISTENING</code>'),
                    @('3', '<code>isql -z</code> conecta local', '<code>isql -user SYSDBA -pass \'senha\' -z</code>', 'Mostra versão, ODS, arquitetura, protocolo'),
                    @('4', 'Conexão remota (se servidor)', 'De estação cliente: <code>isql -user SYSDBA -pass \'senha\' servidor/3050:alias</code>', 'Conecta sem erro'),
                    @('5', 'BPA abre e conecta', 'Abrir BPA → login → tela principal', 'Sem "Erro de conexão"'),
                    @('6', 'SIA abre e conecta', 'Abrir SIA → processar remessa teste', 'Sem erro de banco'),
                    @('7', '<code>gbak</code> backup/restore teste', '<code>gbak -b ...</code> → <code>gbak -c ...</code> em base teste', 'Completa sem erros'),
                    @('8', '<code>nbackup</code> (incremental) teste', '<code>nbackup -L -U SYSDBA -P senha alias</code> → <code>nbackup -N</code>', 'Trava/libera base OK'),
                    @('9', 'Log do Firebird limpo', '<code>type "C:\Program Files\Firebird\Firebird_3_0\firebird.log"</code>', 'Sem erros recorrentes (ex.: "lock manager", "page checksum")'),
                    @('10', 'Configurações aplicadas', '<code>type firebird.conf | findstr "DefaultDbCachePages\|ForcedWrites\|WireCrypt"</code>', 'Valores esperados')
                )
                assinatura = $true
            }
            '7' = @{
                titulo = 'Como reverter (rollback)'
                tabela = @(
                    @('<strong>Falha na instalação / serviços não sobem</strong>', '1. Desinstalar Firebird novo (Painel de Controle).<br>2. Restaurar pasta de instalação anterior do backup (<code>C:\Backup\Firebird_&lt;versão&gt;_&lt;data&gt;</code> → <code>C:\Program Files\Firebird\...</code>).<br>3. Recriar serviço (se necessário): <code>instsvc.exe install -auto -name FirebirdServerDefaultInstance</code> (ver <code>README.instsvc.txt</code>).<br>4. Iniciar serviços → testar.'),
                    @('<strong>Migração 2.5→3.0 falhou / base corrompida no restore</strong>', '1. Manter Firebird 3.0 instalado.<br>2. Apagar base <code>.fdb</code> criada com falha.<br>3. Refazer <code>gbak -c</code> a partir do <code>.fbk</code> do 2.5 (backup íntegro).<br>4. Se <code>.fbk</code> também corrompido → restaurar cópia física da base <code>.fdb</code> do 2.5 (backup de arquivo frio: serviço parado + cópia do arquivo).<br>5. Se nada funcionar → acionar suporte especializado Firebird/DATASUS.'),
                    @('<strong>Atualização de patch quebrou compatibilidade (raro)</strong>', '1. Desinstalar patch.<br>2. Reinstalar versão anterior (instalador salvo).<br>3. Restaurar <code>firebird.conf</code>/<code>databases.conf</code> do backup.<br>4. Bases <code>.fdb</code> <strong>não são alteradas</strong> por patch de engine — devem abrir normal.'),
                    @('<strong>Senha SYSDBA perdida após instalação</strong>', 'Ver "Recuperação de senha SYSDBA" em "Solução de problemas" (seção 9).')
                )
                perigo = '<strong>Rollback de versão maior (3.0 → 2.5) NÃO é suportado nativamente.</strong> Bases ODS 12 não abrem no 2.5. Só restaure backup <code>.fbk</code> feito no 2.5 <em>antes</em> da migração.'
            }
            '8' = @{
                titulo = 'Solução de problemas'
                tabela = @(
                    @('Instalador não abre / "Não é um aplicativo Win32 válido"', 'Download corrompido / arquitetura errada / AV bloqueou', '1. Rebaixar + conferir SHA-256. 2. Verificar se é 32-bit (roda em WoW64). 3. Desativar AV temporário.'),
                    @('"Access denied" / instalação falha no meio', 'Sem permissão de Administrador / pasta destino protegida / arquivo em uso', '1. Executar como Administrador. 2. Parar serviços Firebird antes. 3. Fechar AV/EDR. 4. Verificar permissões NTFS em <code>C:\Program Files\Firebird</code>.'),
                    @('Serviço Firebird não inicia / "Error 1053"', 'Porta 3050 ocupada / <code>firebird.conf</code> inválido / DLLs faltando / permissão pasta', '1. <code>netstat -an | findstr 3050</code> → matar processo ou mudar porta em <code>firebird.conf</code> (<code>RemoteServicePort</code>). 2. Ver <code>firebird.log</code> (pasta instalação). 3. <code>sfc /scannow</code> + reinstalar VC++ Redist. 4. Verificar se conta do serviço (LocalSystem ou usuário dedicado) tem acesso à pasta.'),
                    @('BPA/SIA: "Erro de conexão com o banco de dados"', 'Firebird parado / porta errada / <code>firebird.conf</code> não aceita remoto / firewall / caminho base errado', '1. <code>services.msc</code> → Firebird rodando? 2. <code>telnet servidor 3050</code>. 3. <code>firebird.conf</code>: <code>RemoteBindAddress = 0.0.0.0</code>, <code>RemoteServicePort = 3050</code>. 4. Firewall: regra entrada 3050 TCP. 5. No BPA: caminho da base correto (UNC se rede).'),
                    @('"Unavailable database" / "Unable to complete network request to host"', 'Protocolo de conexão / string de conexão errada / IPv6 vs IPv4', '1. Use <code>localhost:alias</code> (XNET local) ou <code>servidor:3050:alias</code> (TCP). 2. No BPA/SIA, configure alias em <code>databases.conf</code> no servidor. 3. Teste <code>isql -user SYSDBA -pass senha servidor:alias</code>.'),
                    @('"Your user name and password are not defined"', 'Usuário não existe no security database / senha errada / plugin de auth mismatch', '1. Conectar local como SYSDBA → <code>CREATE USER ...</code> ou <code>ALTER USER ...</code>. 2. Verificar <code>AuthServer</code> em <code>firebird.conf</code> (Srp, Win_Sspi). 3. Se legado: <code>WireCrypt = Disabled</code>, <code>UserManager = Legacy_UserManager</code> (não recomendado).'),
                    @('"Database file appears corrupt" / "Checksum error on page"', 'Corrupção física (disco, queda de energia, <code>ForcedWrites=0</code>, kill -9)', '1. <code>gfix -v -full -user SYSDBA -pass senha alias</code> (valida). 2. <code>gfix -mend -user SYSDBA -pass senha alias</code> (tenta reparar — <strong>pode perder dados</strong>). 3. <strong>Melhor:</strong> restore do último backup <code>.fbk</code> válido (<code>gbak -c</code>). 4. Verificar hardware (SMART, RAM, controladora RAID).'),
                    @('Backup <code>gbak</code> falha com "I/O error" / "lock conflict"', 'Base corrompida / usuários conectados / disco cheio / permissão', '1. <code>gfix -shut -force 0 alias</code> (desliga base) → backup → <code>gfix -online alias</code>. 2. Verificar espaço em disco. 3. <code>gbak -g</code> (garbage collect) antes do backup.'),
                    @('Lentidão extrema / CPU 100% no <code>firebird.exe</code>', 'Consulta mal otimizada / índices faltando / cache pequeno / <code>ForcedWrites=0</code> perigoso / estatísticas desatualizadas', '1. <code>gstat -h alias</code> → ver ODS, sweep interval. 2. <code>SET STATISTICS ON</code> no isql → analisar planos. 3. Ajustar <code>DefaultDbCachePages</code>. 4. <code>gfix -housekeeping 0</code> (desliga sweep automático) + agendar sweep noturno. 5. <code>ForcedWrites = 1</code> <strong>sempre</strong>.'),
                    @('Erro "Multiple Firebird instances using same port"', 'Duas instalações (ex.: 2.5 e 3.0) rodando juntas na porta 3050', '1. Parar uma (desinstalar ou mudar porta no <code>firebird.conf</code> → <code>RemoteServicePort = 3051</code>). 2. Atualizar clientes para nova porta.'),
                    @('Cliente 32-bit não conecta no Firebird 64-bit', '<code>fbclient.dll</code> 32-bit não encontrado / WoW64 redirecionamento', '1. Instalador 64-bit coloca <code>fbclient.dll</code> 32-bit em <code>$(install)\WOW64</code> + copia para <code>C:\Windows\SysWOW64</code> (se marcado). 2. Verificar se <code>C:\Windows\SysWOW64\fbclient.dll</code> existe e é 32-bit. 3. Ou instalar Firebird 32-bit no servidor (roda em WoW64).')
                )
                recuperacao = @(
                    'Parar serviço: <code>net stop "Firebird Server"</code>.',
                    'Editar <code>firebird.conf</code> → adicionar temporariamente: <code>AuthServer = Legacy_Auth</code> e <code>UserManager = Legacy_UserManager</code> e <code>WireCrypt = Disabled</code>.',
                    'Iniciar serviço: <code>net start "Firebird Server"</code>.',
                    'Conectar com <code>gsec</code> (legado) ou <code>isql</code> com senha <code>masterkey</code> (padrão legado):<br><pre class="mono"><code>gsec -user SYSDBA -pass masterkey -modify SYSDBA -pw NovaSenhaForte123!</code></pre>',
                    'Parar serviço → restaurar <code>firebird.conf</code> original (Srp, Win_Sspi, WireCrypt=Enabled) → iniciar serviço.',
                    'Testar com nova senha.',
                    '<strong>Firebird 3.0+ com Srp:</strong> se não funcionou, use o arquivo <code>SYSDBA.password</code> gerado na instalação (pasta de instalação) ou reinstale definindo senha conhecida.'
                )
            }
            '9' = @{
                titulo = 'Boas práticas e recomendações'
                tabela = @(
                    @('<strong>Arquitetura</strong>', 'Use Firebird <strong>64-bit</strong> no servidor (melhor uso de RAM > 4 GB). Cliente BPA 32-bit conecta via <code>fbclient.dll</code> 32-bit (WoW64).'),
                    @('<strong>Modo Servidor</strong>', '<strong>Superserver</strong> para BPA/SIA (cache compartilhado, SMP nativo no FB 3.0+). Classic só se houver muitas bases isoladas ou necessidade de processos separados.'),
                    @('<strong>Cache de páginas</strong>', '<code>DefaultDbCachePages = 8192</code> (64 MB) a <code>32768</code> (256 MB) conforme RAM. Não ultrapasse 50% da RAM livre.'),
                    @('<strong>ForcedWrites</strong>', '<strong>SEMPRE = 1 (On)</strong>. <code>0</code> (Off) só em base <em>read-only</em> ou teste. Risco de corrupção silenciosa em queda de energia.'),
                    @('<strong>Sweep / Housekeeping</strong>', 'Intervalo padrão 20.000. Para bases grandes: aumente para 100.000 + agende <code>gfix -sweep</code> noturno via Task Scheduler.'),
                    @('<strong>Backups</strong>', '<strong>Diário</strong> via <code>gbak -b -g -v</code> (garbage collect + verbose). Guarde <strong>3 gerações</strong> (pai/filho/neto) + mensal fora do site. Teste restore <strong>mensalmente</strong>.'),
                    @('<strong>Backup incremental</strong>', '<code>nbackup</code> (Firebird 2.5+) para bases grandes — bloqueia gravação por segundos, copia páginas alteradas. Requer planejamento.'),
                    @('<strong>Monitoramento</strong>', '<code>fbmgr</code> / <code>fbmon</code> / scripts <code>isql</code> consultando tabelas <code>MON$</code>. Alertas: conexões > 80% do max, sweep rodando em horário comercial, disco > 80%, <code>firebird.log</code> erros.'),
                    @('<strong>Segurança</strong>', '- Senha SYSDBA forte + cofre.<br>- <code>WireCrypt = Enabled</code> (FB 3+).<br>- <code>AuthServer = Srp, Win_Sspi</code>.<br>- <code>DatabaseAccess = Restrict</code> (lista pastas permitidas em <code>databases.conf</code>).<br>- Desabilitar <code>Engine12</code> (embedded) se não usado: <code>Providers = Remote,Loopback</code>.<br>- Firewall: só porta 3050 entrada, só IPs autorizados.'),
                    @('<strong>Atualizações</strong>', 'Acompanhe <a href="https://firebirdsql.org/en/release-notes/" target="_blank" rel="noopener">firebirdsql.org/en/release-notes/</a>. Aplique patches de segurança (ex.: 3.0.14 → 3.0.15). Teste em homologação antes de produção.'),
                    @('<strong>Documentação</strong>', 'Mantenha inventário: versão FB, ODS, caminho instalação, pasta bases, aliases (<code>databases.conf</code>), senhas (cofre), backups (local, frequência, última validação), responsáveis.')
                )
            }
            '10' = @{
                titulo = 'Checklist final'
                limpa = @(
                    'Hash SHA-256 conferido',
                    'Executado como Administrador',
                    'Pasta destino padrão (sem acentos/espaços)',
                    'Componentes: Server + Client + Tools',
                    'Modo: Superserver',
                    'Serviço: Automático + Guardian (opcional)',
                    'Senha SYSDBA forte definida (≠ <code>masterkey</code>)',
                    'Serviços rodando (<code>services.msc</code>)',
                    'Porta 3050 ouvindo (<code>netstat</code>)',
                    '<code>isql -z</code> conecta e mostra versão correta',
                    '<code>firebird.conf</code> ajustado (cache, ForcedWrites=1, WireCrypt, RemoteBindAddress)',
                    'Firewall regra entrada 3050 TCP (se servidor rede)',
                    'Teste conexão remota (estação cliente)',
                    'BPA/SIA conectam e operam',
                    'Backup teste <code>gbak</code> OK',
                    'Documentação/inventário atualizado'
                )
                atualizacao = @(
                    'Backup <strong>todas</strong> bases (<code>.fbk</code> válidos testados)',
                    'Backup pasta instalação + configs',
                    'Serviços parados',
                    'Versão antiga removida (migração maior) ou instalador novo na mesma pasta (patch)',
                    'Senha SYSDBA preservada/redefinida',
                    'Configs (<code>firebird.conf</code>, <code>databases.conf</code>) reaplicadas',
                    'Serviços rodando',
                    '<code>isql -z</code> versão nova',
                    'Restore das bases (migração maior) / bases abrem normal (patch)',
                    'Security database atualizada (migração maior)',
                    'BPA/SIA conectam, digitam, exportam',
                    'Backup pós-atualização gerado'
                )
            }
            '11' = @{
                titulo = 'Suporte'
                tabela = @(
                    @('<strong>Firebird Official Documentation</strong>', '<a href="https://firebirdsql.org/en/documentation/" target="_blank" rel="noopener">firebirdsql.org/en/documentation/</a> — Quick Start Guide 3.0, Release Notes, Reference Manuals'),
                    @('<strong>Firebird 3 Quick Start Guide (HTML)</strong>', '<a href="https://firebirdsql.org/manual/qsg3.html" target="_blank" rel="noopener">firebirdsql.org/manual/qsg3.html</a> — instalação, configuração, segurança, backup'),
                    @('<strong>Firebird Release Notes</strong>', '<a href="https://firebirdsql.org/en/release-notes/" target="_blank" rel="noopener">firebirdsql.org/en/release-notes/</a> — <em>Compatibility Issues</em>, <em>Installation Notes</em>, <em>New Features</em> por versão'),
                    @('<strong>Firebird Downloads (oficiais)</strong>', '<a href="https://firebirdsql.org/en/server-packages/" target="_blank" rel="noopener">firebirdsql.org/en/server-packages/</a> · GitHub Releases: <a href="https://github.com/FirebirdSQL/firebird/releases" target="_blank" rel="noopener">github.com/FirebirdSQL/firebird/releases</a>'),
                    @('<strong>DATASUS Manual Firebird Win7 (PDF legado)</strong>', '<code>ftp://arpoador.datasus.gov.br/siasus/Documentos/Manual_Instalacao_FIREBIRD_Win7.pdf</code>'),
                    @('<strong>Listas de discussão / Suporte comunitário</strong>', '<a href="https://firebirdsql.org/en/support/" target="_blank" rel="noopener">firebirdsql.org/en/support/</a> — firebird-support@yahoogroups.com, firebird-devel, StackOverflow tag <code>firebird</code>'),
                    @('<strong>IBPhoenix (comercial/consultoria)</strong>', '<a href="https://www.ibphoenix.com/" target="_blank" rel="noopener">ibphoenix.com</a> — ferramentas, livros, suporte pago'),
                    @('<strong>Suporte SEMUSA (interno)</strong>', 'Ramal / e-mail / sistema de chamados — <strong>registre número do chamado</strong>')
                )
                dica = '<strong>Antes de abrir chamado:</strong> tenha — versão Firebird (<code>isql -z</code>), ODS da base (<code>gstat -h</code>), SO/arquitetura, <code>firebird.conf</code> relevante, <code>firebird.log</code> (últimas 100 linhas), print do erro, backup disponível (sim/não), hash do instalador usado.'
                historico = @(
                    @('1.0', '08/12/2026', 'SEMUSA — Suporte BPA', 'Criação inicial baseada em Firebird 3 Quick Start Guide oficial, Release Notes, manual DATASUS legado e boas práticas de produção.'),
                    @('—', '—', '[Preencher]', '[Preencher na próxima revisão]')
                )
            }
        }
    }
)

$Hoje = '08/12/2026'

# ============================================================
# FUNÇÕES AUXILIARES
# ============================================================

function GerarTabelaMetaHtml($tabela) {
    $html = '<table class="table table--meta">`n  <tbody>`n'
    foreach ($row in $tabela) {
        $html += "    <tr>`n      <th scope=`"row`">$($row[0])</th>`n      <td>$($row[1])</td>`n    </tr>`n"
    }
    $html += '  </tbody>`n</table>`n'
    return $html
}

function GerarTabelaHtml($tabela, $headers = $null) {
    if (-not $tabela -or $tabela.Count -eq 0) { return '' }
    
    if (-not $headers) {
        $ncols = $tabela[0].Count
        if ($ncols -eq 4) { $headers = @('#', 'Verificação', 'Como testar', 'Critério de aceite') }
        elseif ($ncols -eq 3) { $headers = @('Sintoma', 'Causa provável', 'Ação recomendada') }
        else { $headers = @('Cenário', 'Procedimento') }
    }
    
    $html = '<table class="table">`n'
    if ($headers) {
        $html += '  <thead>`n    <tr>`n'
        foreach ($h in $headers) { $html += "      <th scope=`"col`">$h</th>`n" }
        $html += '    </tr>`n  </thead>`n'
    }
    $html += '  <tbody>`n'
    foreach ($row in $tabela) {
        $html += '    <tr>`n'
        foreach ($cell in $row) { $html += "      <td>$cell</td>`n" }
        $html += '    </tr>`n'
    }
    $html += '  </tbody>`n</table>`n'
    return $html
}

function GerarTabelaMetaHtml($tabela) {
    $html = '<table class="table table--meta">`n  <tbody>`n'
    foreach ($row in $tabela) {
        $html += "    <tr>`n      <th scope=`"row`">$($row[0])</th>`n      <td>$($row[1])</td>`n    </tr>`n"
    }
    $html += '  </tbody>`n</table>`n'
    return $html
}

function GerarPassosHtml($passos, $roomy = $false) {
    $cls = 'steps'
    if ($roomy) { $cls += ' steps--roomy' }
    $html = "<ol class=`"$cls`">`n"
    foreach ($item in $passos) {
        $html += "  <li>`n    <span class=`"step-title`">$($item[0])</span>`n    <p>$($item[1])</p>`n  </li>`n"
    }
    $html += '</ol>`n'
    return $html
}

function GerarChecklistHtml($itens) {
    $html = '<ul class="checklist" aria-label="Checklist">`n'
    foreach ($item in $itens) {
        $html += "  <li><span class=`"check-box`" aria-hidden=`"true`"></span><span>$item</span></li>`n"
    }
    $html += '</ul>`n'
    return $html
}

function GerarCalloutHtml($tipo, $label, $conteudo) {
    $icons = @{ info = 'i'; warning = '!'; danger = '!'; tip = '✓' }
    $icon = $icons[$tipo]
    if (-not $icon) { $icon = 'i' }
    return @"
<aside class="callout callout--$tipo" role="note" aria-label="$label">
  <span class="callout__icon" aria-hidden="true">$icon</span>
  <div class="callout__body">
    <span class="callout__label">$label</span>
    <p>$conteudo</p>
  </div>
</aside>
"@
}

function GerarManual($manual) {
    $secoes = $manual.secoes
    $numSecoes = $secoes.Count
    $paginaAtual = 3
    
    $htmlParts = @()
    
    # HEAD
    $htmlParts += @"
<!DOCTYPE html>
<html lang="pt-BR">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <meta name="color-scheme" content="light">
  <title>Manual de Instalação e Atualização — $($manual.titulo) | SEMUSA</title>
  <meta name="author" content="Secretaria Municipal de Saúde de Porto Velho — SEMUSA">
  <meta name="description" content="Manual técnico de instalação e atualização do $($manual.tituloCurto) para unidades de saúde SEMUSA.">
  <meta name="keywords" content="SEMUSA, $($manual.tituloCurto), instalação, atualização, DATASUS, Porto Velho">
  <link rel="stylesheet" href="../template/manual.css">
</head>
<body>
"@
    
    $secao1 = $secoes['1']
    $alertaHtml = ''
    if ($secao1.ContainsKey('alerta')) {
        $alertaHtml = '<p class="cover__notice"><strong>⚠️ Alerta:</strong> ' + ($secao1["alerta"] -replace '<ol>', '' -replace '</ol>', '' -replace '<li>', '• ' -replace '</li>', '') + '</p>'
    } elseif ($manual.ContainsKey('alertaCritico')) {
        $alertaHtml = '<p class="cover__notice"><strong>⚠️ Alerta crítico:</strong> ' + $manual.alertaCritico + '</p>'
    }
    
    # ========== PÁGINA 1 - CAPA ==========
    $htmlParts += @"
  <!-- =====================================================================
       PÁGINA 1 — CAPA
       ===================================================================== -->
  <article class="page page--cover" data-page="1" aria-labelledby="titulo-manual">
    <div class="cover">
      <div class="cover__band" aria-hidden="true">
        <span class="cover__band-blue"></span>
        <span class="cover__band-green"></span>
      </div>

      <div class="cover__inner">
        <header class="cover__top">
          <img class="cover__logo" src="../logo_prefeitura.png" alt="Logo da Prefeitura de Porto Velho">
          <div class="cover__org">
            <span class="cover__org-name">Prefeitura de Porto Velho</span>
            <span class="cover__org-dept">Secretaria Municipal de Saúde</span>
            <span class="badge badge--green">SEMUSA</span>
          </div>
        </header>

        <div class="cover__hero">
          <p class="cover__kicker">Manual técnico • $($manual.tituloCurto)</p>
          <h1 class="cover__title" id="titulo-manual">
            Manual de Instalação<br>
            <span class="cover__title-accent">e Atualização</span>
          </h1>
          <p class="cover__subtitle">
            $($manual.titulo) — $($manual.tituloCurto)<br>
            Versão do documento 1.0 — Emissão $Hoje
          </p>
          <div class="cover__rule" aria-hidden="true"></div>
          <p class="cover__summary">
$($secoes['1'].conteudo)
$($secoes['1'].extra)
$($secoes['1'].publico)
          </p>
$alertaHtml
        </div>

        <dl class="cover__meta">
          <div class="cover__meta-item">
            <dt>Código</dt>
            <dd>$($manual.codigo)</dd>
          </div>
          <div class="cover__meta-item">
            <dt>Versão</dt>
            <dd>1.0</dd>
          </div>
          <div class="cover__meta-item">
            <dt>Emissão</dt>
            <dd>$Hoje</dd>
          </div>
          <div class="cover__meta-item">
            <dt>Páginas</dt>
            <dd>$($manual.paginas)</dd>
          </div>
        </dl>

        <footer class="cover__footer">
          <span>Secretaria Municipal de Saúde • Prefeitura de Porto Velho</span>
          <span class="cover__page">Página 1 de $($manual.paginas)</span>
        </footer>
      </div>
    </div>
  </article>
"@
    
    # ========== PÁGINA 2 - FICHA TÉCNICA E SUMÁRIO ==========
    $fichaRows = @(
        @('Documento', "Manual de Instalação e Atualização — $($manual.titulo)"),
        @('Código', $manual.codigo),
        @('Versão do manual', '1.0'),
        @('Emissão', $Hoje),
        @('Órgão responsável', 'Secretaria Municipal de Saúde de Porto Velho — SEMUSA'),
        @('Unidade técnica', 'Coordenação de Tecnologia da Informação — SEMUSA'),
        @('Público-alvo', $manual.publico),
        @('Classificação', 'Uso interno'),
        @('Arquivo instalador', "$($manual.arquivoInstalador) ($($manual.tamanho))"),
        @('SHA-256', "<code class=`"mono`">$($manual.sha256)</code>"),
        @('Tipo empacotamento', $manual.tipoEmpacotamento),
        @('Versão do recurso', $manual.versaoRecurso),
        @('Fonte oficial', $manual.fonteOficial),
        @('Dependência crítica', $manual.dependencia),
        @('Contato', 'gecav.semusa@portovelho.ro.gov.br'),
        @('Elaboração', 'Equipe técnica SEMUSA'),
        @('Revisão e aprovação', 'A definir')
    )
    
    $fichaHtml = GerarTabelaMetaHtml $fichaRows
    
    # Sumário
    $sumarioHtml = '<ol class="toc">`n'
    $i = 0
    foreach ($num in $secoes.Keys) {
        $secao = $secoes[$num]
        $pagina = $i + 3
        $sumarioHtml += @"
  <li>
    <a href="#sec-$num">
      <span class="toc__title">$num. $($secao.titulo)</span>
      <span class="toc__dots" aria-hidden="true"></span>
      <span class="toc__page">$pagina</span>
    </a>
  </li>
`n
        $i++
    }
    $sumarioHtml += '</ol>`n'
    
    $htmlParts += @"
  <!-- =====================================================================
       PÁGINA 2 — FICHA TÉCNICA E SUMÁRIO
       ===================================================================== -->
  <article class="page" data-page="2" aria-labelledby="titulo-ficha">
    <header class="page-header">
      <div class="page-header__brand">
        <img class="page-header__logo" src="../logo_prefeitura.png" alt="Logo da Prefeitura de Porto Velho">
        <div class="page-header__org">
          <strong>SEMUSA</strong>
          <span>Secretaria Municipal de Saúde</span>
        </div>
      </div>
      <div class="page-header__doc">
        <strong>Manual $($manual.tituloCurto)</strong>
        <span>Ficha técnica e sumário</span>
      </div>
    </header>

    <div class="page-main">
      <h2 class="page-title" id="titulo-ficha">Ficha técnica</h2>
      <p class="lead">Identificação e controle do documento.</p>

      $fichaHtml

      <h2 class="page-title" id="titulo-sumario">Sumário</h2>
      <nav aria-label="Sumário do documento">
        $sumarioHtml
      </nav>

      <aside class="callout callout--info" role="note" aria-label="Nota sobre o manual">
        <span class="callout__icon" aria-hidden="true">i</span>
        <div class="callout__body">
          <span class="callout__label">Nota</span>
          <p>Manual baseado em fontes oficiais DATASUS/Firebird. O instalador <strong>não possui assinatura digital</strong>; sempre confira o SHA-256 antes de executar.</p>
        </div>
      </aside>
    </div>

    <footer class="page-footer">
      <span class="page-footer__code">$($manual.codigo) • v1.0</span>
      <span>Uso interno</span>
      <span class="page-footer__page">Página 2 de $($manual.paginas)</span>
    </footer>
  </article>
"@
    
    # ========== PÁGINAS 3+ - SEÇÕES ==========
    $paginaAtual = 3
    foreach ($num in $secoes.Keys) {
        if ($paginaAtual -gt $manual.paginas) { break }
        
        $secao = $secoes[$num]
        
        $secaoHtml = @"
  <!-- =====================================================================
       PÁGINA $paginaAtual — SEÇÃO $num
       ===================================================================== -->
  <article class="page" data-page="$paginaAtual" aria-labelledby="sec-$num">
    <header class="page-header">
      <div class="page-header__brand">
        <img class="page-header__logo" src="../logo_prefeitura.png" alt="Logo da Prefeitura de Porto Velho">
        <div class="page-header__org">
          <strong>SEMUSA</strong>
          <span>Secretaria Municipal de Saúde</span>
        </div>
      </div>
      <div class="page-header__doc">
        <strong>Manual $($manual.tituloCurto)</strong>
        <span>Seção $num</span>
      </div>
    </header>

    <div class="page-main">
      <h2 class="section-title" id="sec-$num">
        <span class="section-title__number">$num</span>
        $($secao.titulo)
      </h2>
"@
        
        # Handler específico para BPA
        if ($manual.id -eq 'bpa') {
            switch ($num) {
                '1' {
                    $secaoHtml += "      <p>`n$($secao.conteudo)`n      </p>`n"
                    if ($secao.ContainsKey('extra')) { $secaoHtml += "      <p>`n$($secao.extra)`n      </p>`n" }
                    if ($secao.ContainsKey('publico')) { $secaoHtml += "      <p>`n$($secao.publico)`n      </p>`n" }
                    if ($secao.ContainsKey('fonte')) { $secaoHtml += "      <p>`n$($secao.fonte)`n      </p>`n" }
                    if ($secao.ContainsKey('alerta')) {
                        $secaoHtml += @"
      <aside class="callout callout--danger" role="note" aria-label="Alerta de segurança">
        <span class="callout__icon" aria-hidden="true">!</span>
        <div class="callout__body">
          <span class="callout__label">Alerta de segurança</span>
          <p>$($secao.alerta)</p>
        </div>
      </aside>
`n
                    }
                    
                    # Seção 2 na mesma página
                    if ($secao.ContainsKey('tabela')) {
                        $secaoHtml += @"
      <h2 class="section-title" id="sec-2">
        <span class="section-title__number">2</span>
        Identificação do arquivo
      </h2>

      $(GerarTabelaMetaHtml $secao.tabela)
"@
                        if ($secao.ContainsKey('nota')) {
                            $secaoHtml += "      <p class=`"small`">$($secao.nota)</p>`n"
                        }
                        if ($secao.ContainsKey('alerta')) {
                            $secaoHtml += @"
      <aside class="callout callout--danger" role="note" aria-label="Alerta de segurança">
        <span class="callout__icon" aria-hidden="true">!</span>
        <div class="callout__body">
          <span class="callout__label">Alerta de segurança</span>
          <p>$($secao.alerta -replace '<ol>', '' -replace '</ol>', '' -replace '<li>', '• ' -replace '</li>', '')</p>
        </div>
      </aside>
`n
                        }
                    }
                }
                '2' {
                    # Antes de começar + Segurança e backup
                    if ($secao.ContainsKey('prereqs')) {
                        $secaoHtml += @"
      <h3 class="subsection-title" id="sec-3-1">3.1 Pré-requisitos obrigatórios</h3>
      <ol class="steps">
`n
                        foreach ($item in $secao.prereqs) {
                            $secaoHtml += "        <li>`n          <span class=`"step-title`">$($item[0])</span>`n          <p>$($item[1])</p>`n        </li>`n"
                        }
                        $secaoHtml += "      </ol>`n`n"
                    }
                    
                    if ($secao.ContainsKey('recomendados')) {
                        $secaoHtml += @"
      <h3 class="subsection-title" id="sec-3-2">3.2 Itens recomendados</h3>
      <ul class="checklist" aria-label="Itens recomendados">
`n
                        foreach ($item in $secao.recomendados) {
                            $secaoHtml += "        <li><span class=`"check-box`" aria-hidden=`"true`"></span><span>$item</span></li>`n"
                        }
                        $secaoHtml += "      </ul>`n`n"
                    }
                    
                    if ($secao.ContainsKey('backupAviso')) {
                        $secaoHtml += @"
      <h2 class="section-title" id="sec-4">
        <span class="section-title__number">4</span>
        Segurança e backup
      </h2>

      <aside class="callout callout--danger" role="note" aria-label="Atenção — Backup do banco de dados">
        <span class="callout__icon" aria-hidden="true">!</span>
        <div class="callout__body">
          <span class="callout__label">Atenção — Backup do banco de dados</span>
          <p>$($secao.backupAviso)</p>
        </div>
      </aside>
"@
                    }
                    if ($secao.ContainsKey('pontoRestauracao')) {
                        $secaoHtml += @"
      <aside class="callout callout--tip" role="note" aria-label="Dica — Ponto de restauração do Windows">
        <span class="callout__icon" aria-hidden="true">✓</span>
        <div class="callout__body">
          <span class="callout__label">Dica — Ponto de restauração</span>
          <p>$($secao.pontoRestauracao)</p>
        </div>
      </aside>
"@
                    }
                }
                '3' {
                    if ($secao.ContainsKey('contexto')) {
                        $secaoHtml += "      <p class=`"lead`"><strong>Contexto:</strong> $($secao.contexto)</p>`n"
                    }
                    if ($secao.ContainsKey('passos')) {
                        $secaoHtml += '      <ol class="steps steps--roomy">`n'
                        foreach ($item in $secao.passos) {
                            $secaoHtml += "        <li>`n          <span class=`"step-title`">$($item[0])</span>`n          <p>$($item[1])</p>`n        </li>`n"
                        }
                        $secaoHtml += '      </ol>`n`n'
                    }
                    if ($secao.ContainsKey('dica')) {
                        $secaoHtml += @"
      <aside class="callout callout--tip" role="note" aria-label="Dica">
        <span class="callout__icon" aria-hidden="true">✓</span>
        <div class="callout__body">
          <span class="callout__label">Dica</span>
          <p>$($secao.dica)</p>
        </div>
      </aside>
`n
                    }
                }
                '4' {
                    if ($secao.ContainsKey('contexto')) {
                        $secaoHtml += "      <p class=`"lead`"><strong>Contexto:</strong> $($secao.contexto)</p>`n"
                    }
                    if ($secao.ContainsKey('passos')) {
                        $secaoHtml += '      <ol class="steps steps--roomy">`n'
                        foreach ($item in $secao.passos) {
                            $secaoHtml += "        <li>`n          <span class=`"step-title`">$($item[0])</span>`n          <p>$($item[1])</p>`n        </li>`n"
                        }
                        $secaoHtml += '      </ol>`n`n'
                    }
                    if ($secao.ContainsKey('aviso')) {
                        $secaoHtml += @"
      <aside class="callout callout--warning" role="note" aria-label="Aviso importante">
        <span class="callout__icon" aria-hidden="true">!</span>
        <div class="callout__body">
          <span class="callout__label">Aviso importante</span>
          <p>$($secao.aviso)</p>
        </div>
      </aside>
"@
                    }
                }
                '5' {
                    if ($secao.ContainsKey('intro')) {
                        $secaoHtml += "      <p>$($secao.intro)</p>`n"
                    }
                    if ($secao.ContainsKey('tabela')) {
                        $secaoHtml += "      $(GerarTabelaHtml $secao.tabela @('#', 'Verificação', 'Como confirmar', 'Evidência sugerida'))`n"
                    }
                    if ($secao.ContainsKey('dica')) {
                        $secaoHtml += @"
      <aside class="callout callout--tip" role="note" aria-label="Dica">
        <span class="callout__icon" aria-hidden="true">✓</span>
        <div class="callout__body">
          <span class="callout__label">Dica</span>
          <p>$($secao.dica)</p>
        </div>
      </aside>
`n
                    }
                }
                '6' {
                    if ($secao.ContainsKey('intro')) {
                        $secaoHtml += "      <p>$($secao.intro)</p>`n"
                    }
                    if ($secao.ContainsKey('passos')) {
                        $secaoHtml += '      <ol class="steps steps--roomy">`n'
                        foreach ($item in $secao.passos) {
                            $secaoHtml += "        <li>`n          <span class=`"step-title`">$($item[0])</span>`n          <p>$($item[1])</p>`n        </li>`n"
                        }
                        $secaoHtml += '      </ol>`n`n'
                    }
                    if ($secao.ContainsKey('perigo')) {
                        $secaoHtml += @"
      <aside class="callout callout--danger" role="note" aria-label="Atenção">
        <span class="callout__icon" aria-hidden="true">!</span>
        <div class="callout__body">
          <span class="callout__label">Atenção</span>
          <p>$($secao.perigo)</p>
        </div>
      </aside>
"@
                    }
                }
                '7' {
                    if ($secao.ContainsKey('tabela')) {
                        $secaoHtml += "      $(GerarTabelaHtml $secao.tabela @('Sintoma', 'Causa provável', 'Ação recomendada'))`n"
                    }
                }
                '8' {
                    if ($secao.ContainsKey('intro')) {
                        $secaoHtml += "      <p>$($secao.intro)</p>`n"
                    }
                    if ($secao.ContainsKey('checklist')) {
                        $secaoHtml += '      <ul class="checklist" aria-label="Checklist de verificação final">`n'
                        foreach ($item in $secao.checklist) {
                            $secaoHtml += "        <li><span class=`"check-box`" aria-hidden=`"true`"></span><span>$item</span></li>`n"
                        }
                        $secaoHtml += '      </ul>`n`n'
                    }
                    if ($secao.ContainsKey('nota')) {
                        $secaoHtml += @"
      <aside class="callout callout--info" role="note" aria-label="Nota sobre o checklist">
        <span class="callout__icon" aria-hidden="true">i</span>
        <div class="callout__body">
          <span class="callout__label">Nota</span>
          <p>$($secao.nota)</p>
        </div>
      </aside>
"@
                    }
                    if ($secao.ContainsKey('registro')) {
                        $secaoHtml += @"
      <h3 class="subsection-title" id="sec-10-1">10.1 Registro de execução</h3>
      <table class="table table--form">
        <caption>Preenchimento manual após a validação</caption>
        <tbody>
          <tr>
            <th scope="row">Data</th>
            <td>____ / ____ / ________</td>
            <th scope="row">Responsável</th>
            <td></td>
          </tr>
          <tr>
            <th scope="row">Unidade</th>
            <td></td>
            <th scope="row">Assinatura</th>
            <td></td>
          </tr>
        </tbody>
      </table>
"@
                    }
                }
                '9' {
                    if ($secao.ContainsKey('card')) {
                        $card = $secao.card
                        $secaoHtml += @"
      <div class="support-card">
        <div class="support-card__intro">
          <strong>$($card.titulo)</strong>
          <p>$($card.texto)</p>
        </div>
        <dl class="support-card__data">
`n
                        foreach ($item in $card.dados) {
                            $secaoHtml += "          <div>`n            <dt>$($item[0])</dt>`n            <dd>$($item[1])</dd>`n          </div>`n"
                        }
                        $secaoHtml += "        </dl>`n      </div>`n`n"
                    }
                    
                    if ($secao.ContainsKey('fontes')) {
                        $secaoHtml += '      <h3 class="subsection-title" id="sec-11-1">11.1 Fontes oficiais consultadas</h3>`n      <ul>`n'
                        foreach ($f in $secao.fontes) {
                            $secaoHtml += "        <li>$f</li>`n"
                        }
                        $secaoHtml += "      </ul>`n"
                    }
                    
                    if ($secao.ContainsKey('lacunas')) {
                        $secaoHtml += '      <h3 class="subsection-title" id="sec-11-2">11.2 Lacunas / itens a validar com a equipe SEMUSA</h3>`n      <ul>`n'
                        foreach ($l in $secao.lacunas) {
                            $secaoHtml += "        <li>$l</li>`n"
                        }
                        $secaoHtml += "      </ul>`n"
                    }
                }
                '10' {
                    if ($secao.ContainsKey('tabela')) {
                        $secaoHtml += "      $(GerarTabelaHtml $secao.tabela @('Versão', 'Data', 'Descrição da alteração', 'Responsável'))`n"
                    }
                    if ($secao.ContainsKey('proxima')) {
                        $secaoHtml += "      <p class=`"small mb-0`">$($secao.proxima)</p>`n"
                    }
                }
            }
        }
        
        # Handler genérico para SIA e Firebird
        else {
            if ($secao.ContainsKey('intro')) { $secaoHtml += "      <p class=`"lead`">$($secao.intro)</p>`n" }
            if ($secao.ContainsKey('conteudo')) { $secaoHtml += "      <p>$($secao.conteudo)</p>`n" }
            if ($secao.ContainsKey('extra')) { $secaoHtml += "      <p>$($secao.extra)</p>`n" }
            if ($secao.ContainsKey('precondicao')) { $secaoHtml += "      <p class=`"lead`"><strong>Pré-condição:</strong> $($secao.precondicao)</p>`n" }
            if ($secao.ContainsKey('contexto')) { $secaoHtml += "      <p class=`"lead`"><strong>Contexto:</strong> $($secao.contexto)</p>`n" }
            if ($secao.ContainsKey('referencia')) { $secaoHtml += "      <p class=`"lead`">$($secao.referencia)</p>`n" }
            if ($secao.ContainsKey('alerta')) {
                $secaoHtml += @"
      <aside class="callout callout--danger" role="note" aria-label="Alerta">
        <span class="callout__icon" aria-hidden="true">!</span>
        <div class="callout__body">
          <span class="callout__label">Alerta</span>
          <p>$($secao.alerta)</p>
        </div>
      </aside>
"@
            }
            if ($secao.ContainsKey('aviso')) {
                $secaoHtml += @"
      <aside class="callout callout--warning" role="note" aria-label="Aviso">
        <span class="callout__icon" aria-hidden="true">!</span>
        <div class="callout__body">
          <span class="callout__label">Aviso</span>
          <p>$($secao.aviso)</p>
        </div>
      </aside>
"@
            }
            if ($secao.ContainsKey('perigo')) {
                $secaoHtml += @"
      <aside class="callout callout--danger" role="note" aria-label="Atenção">
        <span class="callout__icon" aria-hidden="true">!</span>
        <div class="callout__body">
          <span class="callout__label">Atenção</span>
          <p>$($secao.perigo)</p>
        </div>
      </aside>
"@
            }
            if ($secao.ContainsKey('dica')) {
                $secaoHtml += @"
      <aside class="callout callout--tip" role="note" aria-label="Dica">
        <span class="callout__icon" aria-hidden="true">✓</span>
        <div class="callout__body">
          <span class="callout__label">Dica</span>
          <p>$($secao.dica)</p>
        </div>
      </aside>
"@
            }
            if ($secao.ContainsKey('nota')) { $secaoHtml += "      <p class=`"small`">$($secao.nota)</p>`n" }
            
            if ($secao.ContainsKey('tabela')) {
                $ncols = if ($secao.tabela.Count -gt 0) { $secao.tabela[0].Count } else { 0 }
                if ($ncols -eq 4) { $headers = @('#', 'Verificação', 'Como testar', 'Critério de aceite') }
                elseif ($ncols -eq 3) { $headers = @('Sintoma', 'Causa provável', 'Ação recomendada') }
                else { $headers = @('Cenário', 'Procedimento') }
                $secaoHtml += "      $(GerarTabelaHtml $secao.tabela $headers)`n"
            }
            
            if ($secao.ContainsKey('passos')) {
                $roomy = if ($secao.ContainsKey('roomy')) { $secao.roomy } else { $false }
                $secaoHtml += GerarPassosHtml $secao.passos $roomy
            }
            
            if ($secao.ContainsKey('passosHash')) {
                $secaoHtml += "      <h3 class=`"subsection-title`">$($secao.passosHash)</h3>`n"
            }
            
            # Checklists múltiplos
            foreach ($key in @('ext', 'bpa', 'sia', 'doc', 'limpa', 'atualizacao')) {
                if ($secao.ContainsKey($key)) {
                    $secaoHtml += "      <h3 class=`"subsection-title`" id=`"sec-$($manual.id)-$key`">$key</h3>`n"
                    $secaoHtml += GerarChecklistHtml $secao[$key]
                }
            }
            
            if ($secao.ContainsKey('refs')) {
                $secaoHtml += '      <p class="small"><strong>Referência oficial:</strong></p>`n      <ul>`n'
                foreach ($r in $secao.refs) {
                    $secaoHtml += "        <li>$r</li>`n"
                }
                $secaoHtml += '      </ul>`n'
            }
            
            if ($secao.ContainsKey('assinatura')) {
                $secaoHtml += '      <p class="small"><strong>✅ Assinatura de validação:</strong> Técnico responsável ___________________ Data ____/____/_______</p>`n'
            }
            
            if ($secao.ContainsKey('dica')) {
                $secaoHtml += @"
      <aside class="callout callout--tip" role="note" aria-label="Dica">
        <span class="callout__icon" aria-hidden="true">✓</span>
        <div class="callout__body">
          <span class="callout__label">Dica</span>
          <p>$($secao.dica)</p>
        </div>
      </aside>
"@
            }
            
            if ($secao.ContainsKey('historico')) {
                $secaoHtml += "      <h3 class=`"subsection-title`" id=`"sec-$($manual.id)-1`">$($secao.titulo) deste manual</h3>`n"
                $secaoHtml += "      $(GerarTabelaHtml $secao.historico @('Versão', 'Data', 'Autor', 'Alteração'))`n"
            }
        }
        
        # Fechar página
        $secaoHtml += @"
    </div>

    <footer class="page-footer">
      <span class="page-footer__code">$($manual.codigo) • v1.0</span>
      <span>Uso interno</span>
      <span class="page-footer__page">Página $paginaAtual de $($manual.paginas)</span>
    </footer>
  </article>
"@
        
        $htmlParts += $secaoHtml
        $paginaAtual++
    }
    
    $htmlParts += '</body>`n</html>'
    return $htmlParts -join "`n"
}

# ============================================================
# EXECUÇÃO PRINCIPAL
# ============================================================

foreach ($manual in $Manuais) {
    $html = GerarManual $manual
    $outputPath = Join-Path $OutputDir $manual.pasta $manual.arquivo
    $dir = Split-Path $outputPath -Parent
    if (-not (Test-Path $dir)) { New-Item -ItemType Directory -Force -Path $dir | Out-Null }
    [IO.File]::WriteAllText($outputPath, $html, [Text.Encoding]::UTF8)
    Write-Host "✅ Gerado: $outputPath"
}

Write-Host "`n✅ Todos os manuais HTML gerados com sucesso!"
Write-Host "Execute o script gerar-pdf.ps1 para cada um."