* linkar com essas libs => C:\Borland\bcc58\Lib\PSDK\crypt32.lib;C:\Borland\bcc58\Lib\PSDK\advapi32.lib;C:\Borland\bcc58\Lib\PSDK\cryptui.lib;
* --------------> https://github.com/malcarli1/Nfe_Classe <----------------- *
/*****************************************************************************
 * SISTEMA  : GERAL                                                          *
 * PROGRAMA : NFE_CLASSE.PRG                                                 *
 * OBJETIVO : CLASSE PARA GERAÇÃO DE XML DE DFE'S - NFE(55) E NFCE(65)       *
 * AUTOR    : Marcelo Antonio Lázzaro Carli                                  *
 * ALTERADO : Rubens Aluotto                                                 *
 *          : Marcelo de Paula                                               *
 *          : Marcelo Brigatti                                               *
 *          : Maurílio Franchin Júnior                                       *
 *          : Jair Barreto                                                   *
 *          : Franklin Brasil                                                *
 * DATA     : 10.06.2025                                                     *
 * ULT. ALT.: 15.12.2026                                                     *
 *****************************************************************************/
#include <hbclass.ch>
#pragma -w0
#IfNdef __XHARBOUR__
   #xcommand TRY => BEGIN SEQUENCE WITH {| oErr | Break( oErr )}
   #xcommand CATCH [<!oErr!>] => RECOVER [USING <oErr>] <-oErr->
#EndIf

*   AS Num       INIT 0 pode conter decimais
*   AS Int ou AS Integer não contém decimais 4.5 vai ser 4

CLASS Malc_GeraXml
   // Configurações iniciais básicas
   VAR cXml                    AS Character INIT []                               // xml gerado
   VAR cUf                     AS Character INIT [35]                             // Grupo B  // SP = 35
   VAR cNf                     AS Character INIT []                               // Grupo B
   VAR cCnpj                   AS Character INIT []                               // Cnpj/Cpf Emitente
   VAR cAmbiente               AS Character INIT [2]                              // Ambiente de Homologação 
   VAR cSerie                  AS Character INIT [1]
   VAR cModelo                 AS Character INIT [55]                             // 55 Nfe ou 65 nfce
   VAR cNrdoc                  AS Character INIT [] 
   VAR cVersao                 AS Character INIT [4.00]                           // Grupo A
   VAR cId                     AS Character INIT []                               // Grupo A
   VAR cCertificado            AS Character INIT []                               // Nome amigável / CN resumido
   VAR cCertNomecer            AS Character INIT []                               // Nome do certificado retornado
   VAR cCertEmissor            AS Character INIT []                               // Nome do Emissor do certificado retornado
   VAR dCertDataini                         INIT CToD( [] )                       // Data Inicial de Validade do certificado retornado
   VAR dCertDatafim                         INIT CToD( [] )                       // Data Final de Validade do certificado retornado
   VAR cCertImprDig            AS Character INIT []                               // Impressão Digital do certificado retornado
   VAR cCertSerial             AS Character INIT []                               // Número Serial do certificado retornado
   VAR nCertVersao             AS Num       INIT 0                                // Versão do certificado retornado
   VAR lCertInstall            AS Logical   INIT .F.                              // Verifica se o Certificado está Instalado no Repositório do Windows
   VAR lCertVencido            AS Logical   INIT .F.                              // Verifica se o Certificado está Vencido

   // Variáveis de Retorno da Consulta CNPJ
   VAR cCnpj_Cnpj              AS Character INIT []
   VAR cCnpj_RazaoSocial       AS Character INIT []
   VAR cCnpj_NomeFantasia      AS Character INIT []
   VAR cCnpj_Situacao          AS Character INIT []
   VAR cCnpj_Logradouro        AS Character INIT []
   VAR cCnpj_Numero            AS Character INIT []
   VAR cCnpj_Bairro            AS Character INIT []
   VAR cCnpj_Municipio         AS Character INIT []
   VAR cCnpj_UF                AS Character INIT []
   VAR cCnpj_CEP               AS Character INIT []
   VAR cCnpj_Email             AS Character INIT []
   VAR cCnpj_Telefone          AS Character INIT []
   VAR cCnpj_CnaePrincipal     AS Character INIT []
   VAR cCnpj_CnaeSecundario    AS Character INIT []
   VAR cCnpj_QSA               AS Character INIT []
   VAR cCnpj_NaturezaJuridica  AS Character INIT []
   VAR cCnpj_CapitalSocial     AS Character INIT []
   VAR cCnpj_Abertura          AS Character INIT []
   VAR cCnpj_Porte             AS Character INIT []
   VAR cCnpj_Tipo              AS Character INIT []
   VAR cCnpj_Complemento       AS Character INIT []
   VAR cCnpj_EFR               AS Character INIT []
   VAR cCnpj_DataSituacao      AS Character INIT []
   VAR cCnpj_MotivoSituacao    AS Character INIT []
   VAR cCnpj_SitEspecial       AS Character INIT []
   VAR cCnpj_DataSitEspecial   AS Character INIT []
   VAR lCnpj_OptanteSimples    AS Logical   INIT .F.
   VAR lCnpj_OptanteSimei      AS Logical   INIT .F.

   // Tag ide - Grupo B
   VAR cNatop                  AS Character INIT [] 
   VAR cMunfg                  AS Character INIT [] 
   VAR dDataE                  AS Date      INIT Date()
   VAR cTimeE                  AS Character INIT Time()
   VAR dDataS                  AS Date      INIT Date()
   VAR cTimeS                  AS Character INIT Time()
   VAR dDPrevEntrega           AS Date      INIT Ctod([//])
   VAR cTpNf                   AS Character INIT [1]                              // 0 - entrada, 1 - saída
   VAR cIdest                  AS Character INIT [1]                              // 1 - Interna, 2 - Interestadual, 3 - Exterior
   VAR cTpImp                  AS Character INIT [1]                              // Tipo de Impressão    1 - Retrato / 2 - Paisagem
   VAR cTpEmis                 AS Character INIT [1]                              // Tipo de Emissão      1 - Normal  / 2 - Contingência FS-IA / 3 - (DESATIVADO) / 4 - Contingência EPEC / 5 - Contingência FS-DA / 6 - Contingência SVC-AN / 7 - Contingência SVC-RS / 9 - Contingência off-line da NFC-e 
   VAR cFinnfe                 AS Character INIT [1]                              // 1 = NF-e normal; 2 = NF-e complementar; 3 = NF-e de ajuste; 4 = Devolução de mercadoria.
   VAR cIndfinal               AS Character INIT [1]                              // Indica operação com consumidor final (0 - não ; 1 - Consumidor Final)
   VAR cIndpres                AS Character INIT [1]                              // Indicador de Presença do comprador no estabelecimento comercial no momento da operação. Opções na Tag fCria_Ide()
   VAR cIndintermed            AS Character INIT [0]
   VAR cIndop                  AS Character INIT []                               // 6 digitos
   VAR cProcemi                AS Character INIT [0]                              // 0 - emissão de NF-e com aplicativo do contribuinte
   VAR cVerproc                AS Character INIT [2026_12]
   VAR dDhCont                 AS Character INIT []                               // Data-hora contingência       FSDA - tpEmis = 5
   VAR cxJust                  AS Character INIT []                               // Justificativa contingência   FSDA - tpEmis = 5
   VAR cRefnfe                 AS Character INIT []                               // Grupo BA
   VAR cTpNfdebito             AS Character INIT []                               // Reforma tributária
   VAR cTpNfcredito            AS Character INIT []                               // Reforma tributária
   VAR cTpcompragov            AS Character INIT []                               // Reforma tributária
   VAR nPredutor               AS Num       INIT 0                                // Reforma tributária 

   // Tag emit - Grupo C
   VAR cXnomee                 AS Character INIT []
   VAR cXfant                  AS Character INIT []
   VAR cXlgre                  AS Character INIT []  
   VAR cNroe                   AS Character INIT []  
   VAR cXcple                  AS Character INIT []  
   VAR cXBairroe               AS Character INIT []  
   VAR cXmune                  AS Character INIT []  
   VAR cUfe                    AS Character INIT []  
   VAR cCepe                   AS Character INIT []  
   VAR cPais                   AS Character INIT [1058]
   VAR cXpaise                 AS Character INIT [BRASIL]
   VAR cFonee                  AS Character INIT []  
   VAR cIee                    AS Character INIT []  
   VAR cIme                    AS Character INIT []  
   VAR cCnaee                  AS Character INIT []  
   VAR cCrt                    AS Character INIT []  
  
   // Tag dest - Grupo E
   VAR cCnpjd                  AS Character INIT []  
   VAR cXnomed                 AS Character INIT []  
   VAR cXlgrd                  AS Character INIT []  
   VAR cXcpld                  AS Character INIT []  
   VAR cNrod                   AS Character INIT []  
   VAR cXBairrod               AS Character INIT []  
   VAR cCmund                  AS Character INIT []  
   VAR cXmund                  AS Character INIT []  
   VAR cUfd                    AS Character INIT []  
   VAR cCepd                   AS Character INIT []  
   VAR cPaisd                  AS Character INIT [1058]
   VAR cXpaisd                 AS Character INIT [BRASIL]
   VAR cFoned                  AS Character INIT []  
   VAR cIndiedest              AS Character INIT [1]
   VAR cIed                    AS Character INIT []  
   VAR cEmaild                 AS Character INIT []  
   VAR cAutxml                 AS Character INIT []  
   VAR cIdestrangeiro          AS Character INIT []  

   // Tag retirada - Grupo F
   VAR cCnpjr                  AS Character INIT []  
   VAR cXnomer                 AS Character INIT []  
   VAR cXfantr                 AS Character INIT []  
   VAR cXlgrr                  AS Character INIT []  
   VAR cXcplr                  AS Character INIT []  
   VAR cNror                   AS Character INIT []  
   VAR cXBairror               AS Character INIT [] 
   VAR cCmunr                  AS Character INIT [] 
   VAR cXmunr                  AS Character INIT [] 
   VAR cUfr                    AS Character INIT [] 
   VAR cCepr                   AS Character INIT [] 
   VAR cPaisr                  AS Character INIT [1058]
   VAR cXpaisr                 AS Character INIT [BRASIL]
   VAR cFoner                  AS Character INIT [] 
   VAR cEmailr                 AS Character INIT [] 
   VAR cIer                    AS Character INIT [] 

   // Tag entrega - Grupo G
   VAR cCnpjg                  AS Character INIT [] 
   VAR cXnomeg                 AS Character INIT [] 
   VAR cXfantg                 AS Character INIT [] 
   VAR cXlgrg                  AS Character INIT [] 
   VAR cXcplg                  AS Character INIT [] 
   VAR cNrog                   AS Character INIT [] 
   VAR cXBairrog               AS Character INIT [] 
   VAR cCmung                  AS Character INIT [] 
   VAR cXmung                  AS Character INIT [] 
   VAR cUfg                    AS Character INIT [] 
   VAR cCepg                   AS Character INIT [] 
   VAR cPaisg                  AS Character INIT [1058]
   VAR cXpaisg                 AS Character INIT [BRASIL]
   VAR cFoneg                  AS Character INIT [] 
   VAR cEmailg                 AS Character INIT [] 
   VAR cIeg                    AS Character INIT [] 

   // Tag prod - Grupo I - Produtos e Serviços da NFe
   VAR nItem                   AS Num       INIT 1
   VAR cProd                   AS Character INIT [] 
   VAR cEan                    AS Character INIT [] 
   VAR cEantrib                AS Character INIT [] 
   VAR cXprod                  AS Character INIT [] 
   VAR cNcm                    AS Character INIT [] 
   VAR cCest                   AS Character INIT [] 
   VAR cCfOp                   AS Character INIT [] 
   VAR cUcom                   AS Character INIT [UN]
   VAR nQcom                   AS Num       INIT 0
   VAR nVuncom                 AS Num       INIT 0
   VAR nVprod                  AS Num       INIT 0
   VAR nVfrete                 AS Num       INIT 0
   VAR nVseg                   AS Num       INIT 0
   VAR nVdesc                  AS Num       INIT 0                                                                    
   VAR nVoutro                 AS Num       INIT 0
   VAR cIndtot                 AS Character INIT [1]                                                  
   VAR vUnComLiq               AS Num       INIT 0                                // Valor unitário de comercialização do produto ou serviço, sem a ienclusão de tributos. // Nota Técnica 2026.008 - Versão 1.00
   VAR vProdLiq                AS Num       INIT 0                                // Valor líquido do produto ou serviço, sem a ienclusão de tributos.                     // Nota Técnica 2026.008 - Versão 1.00  
   VAR cInfadprod              AS Character INIT []                               // Grupo V
   VAR cXped                   AS Character INIT []                               // Grupo I05
   VAR nNitemped               AS Int       INIT 0                                // Grupo I05
   VAR cNfci                   AS Character INIT []                               // Grupo I07
   VAR cBenef                  AS Character INIT [] 

   // TAG DI - Grupo I01 - Configuracoes para IMPORTACAO CFOP com início "3"      // Colaboração Rubens Aluotto - 16/06/2025
   VAR cNdi                    AS Character INIT [] 
   VAR dDdi                    AS Date      INIT CToD( [] )
   VAR cXlocdesemb             AS Character INIT [] 
   VAR cUfdesemb               AS Character INIT [] 
   VAR dDdesemb                AS Date      INIT CToD( [] )
   VAR nTpviatransp            AS Int       INIT 0
   VAR nVafrmm                 AS Num       INIT 0
   VAR nTpintermedio           AS Int       INIT 0
   VAR cCnpja                  AS Character INIT [] 
   VAR cUfterceiro             AS Character INIT [] 
   VAR cCexportador            AS Character INIT [] 

   // TAG adi - Grupo I01 - Grupo de Adições (SubGrupo da TAG DI) 
   VAR nNadicao                AS Int       INIT 0                                // Número da Adição 
   VAR nNseqadic               AS Int       INIT 0                                // Número sequencial do ítem dentro da Adição
   VAR cCfabricante            AS Character INIT []                               // Código do fabricante estrangeiro, usado nos sistemas internos de informação do emitente da NF-e 
   VAR nVdescdi                AS Num       INIT 0                                // Valor do desconto do item da DI – Adição
   VAR cNdraw                  AS Character INIT []                               // Número do ato concessório de Drawback (O número do Ato Concessório de Suspensão deve ser preenchido com 11 dígitos (AAAANNNNNND)
   VAR nNre                    AS Int       INIT 0                                // Número do Registro de Exportação
   VAR cChnfe                  AS Character INIT []                               // Chave de Acesso da NF-e recebida para exportação NF-e recebida com fim específico de exportação. No caso de operação com CFOP 3.503, informar a chave de acesso da NF-e que efetivou a exportação 
   VAR nQexport                AS Num       INIT 0                                // Quantidade do item realmente exportado A unidade de medida desta quantidade é a unidade de comercialização deste item. No caso de operação com CFOP 3.503, informar a quantidade de mercadoria devolvida

   // Grupo JA. Detalhamento Específico de Veículos novos
   VAR cTpOp                   AS Character INIT [] 
   VAR cChassi                 AS Character INIT [] 
   VAR cCor                    AS Character INIT [] 
   VAR cXcor                   AS Character INIT [] 
   VAR cPot                    AS Character INIT []              
   VAR cCilin                  AS Character INIT [] 
   VAR nPesolvei               AS Num       INIT 0                                             
   VAR nPesobvei               AS Num       INIT 0 
   VAR cNserie                 AS Character INIT [] 
   VAR cTpcomb                 AS Character INIT []                                            
   VAR cNmotor                 AS Character INIT [] 
   VAR nCmt                    AS Num       INIT [] 
   VAR cDist                   AS Character INIT [] 
   VAR cAnomod                 AS Character INIT [] 
   VAR cAnofab                 AS Character INIT [] 
   VAR cTpveic                 AS Character INIT [] 
   VAR cEspveic                AS Character INIT [] 
   VAR cVin                    AS Character INIT [] 
   VAR cCondveic               AS Character INIT [] 
   VAR cCmod                   AS Character INIT []                                                  
   VAR cCordenatran            AS Character INIT [] 
   VAR cLota                   AS Character INIT [] 
   VAR cTprest                 AS Character INIT [] 

   // Tag med - Grupo K. Detalhamento Específico de Medicamento e de matérias-primas farmacêuticas
   VAR cProdanvisa             AS Character INIT [] 
   VAR cXmotivoisencao         AS Character INIT [] 
   VAR nVpmc                   AS Num       INIT 0

   // Tag arma - Grupo L. Detalhamento Específico de Armamentos
   VAR cTparma                 AS Character INIT [] 
   VAR cNserie_a               AS Character INIT [] 
   VAR cNcano                  AS Character INIT [] 
   VAR cDescr_a                AS Character INIT [] 

   // Tag comb - Grupo LA - Combustíveis
   VAR cCprodanp               AS Character INIT []                               // Código de produto da ANP
   VAR cDescanp                AS Character INIT []                               // Descrição do produto conforme ANP
   VAR nQtemp                  AS Num       INIT 0                                // Quantidade de combustível faturada à temperatura ambiente.
   VAR nQbcprod                AS Num       INIT 0                                // Informar a BC da CIDE em quantidade
   VAR nValiqprod              AS Num       INIT 0                                // Informar o valor da alíquota em reais da CIDE
   VAR nVcide                  AS Num       INIT 0                                // Informar o valor da CIDE

   // Tag Icms - Grupo N
   VAR cOrig                   AS Character INIT [0]
   VAR cCsticms                AS Character INIT [] 
   VAR cModbc                  AS Character INIT [3]
   VAR nVbc                    AS Num       INIT 0
   VAR nPicms                  AS Num       INIT 0
   VAR nVicms                  AS Num       INIT 0
   VAR cModbcst                AS Character INIT [3]
   VAR nPmvast                 AS Num       INIT 0
   VAR nPredbcst               AS Num       INIT 0
   VAR nVbcst                  AS Num       INIT 0
   VAR nPicmst                 AS Num       INIT 0
   VAR nVicmsst                AS Num       INIT 0
   VAR nPredbc                 AS Num       INIT 0
   VAR nPcredsn                AS Num       INIT 0
   VAR nVcredicmssn            AS Num       INIT 0
   VAR nVbcstret               AS Num       INIT 0
   VAR nVicmstret              AS Num       INIT 0
   VAR nPst                    AS Num       INIT 0
   VAR nVicmssubstituto        AS Num       INIT 0
      
   // Tag Grupo NA. ICMS para a UF de destino                                     // Marcelo Brigatti
   VAR nVbcufdest              AS Num       INIT 0
   VAR nVbcfcpufdest           AS Num       INIT 0
   VAR nPfcpufdest             AS Num       INIT 0
   VAR nPicmsufdest            AS Num       INIT 0
   VAR nPicmsinter             AS Num       INIT 0
   VAR nPicmsinterpart         AS Num       INIT 0
   VAR nVfcpufdest             AS Num       INIT 0
   VAR nVicmsufdest            AS Num       INIT 0
   VAR nVicmsufremet           AS Num       INIT 0

   // Tag Ipi - Grupo O
   VAR cCenq                   AS Character INIT [] // [999]
   VAR cCstipi                 AS Character INIT [53]
   VAR cCstipint               AS Character INIT [] 
   VAR nVipi                   AS Num       INIT 0
   VAR nVbcipi                 AS Num       INIT 0
   VAR nPipi                   AS Num       INIT 0

   // Imposto de Importação 
   // TAG II - Grupo P - Grupo Imposto de Importação                              // (Informar apenas quando o item for sujeito ao II) 
   VAR nVbci                   AS Num       INIT 0                                // Valor BC do Imposto de Importação
   VAR nVdespadu               AS Num       INIT 0                                // Valor despesas aduaneiras
   VAR nVii                    AS Num       INIT 0                                // Valor Imposto de Importação
   VAR nViof                   AS Num       INIT 0                                // Valor Imposto sobre Operações Financeiras 

   // Tag Pis/Cofins - Grupo Q e S
   VAR cCstPis                 AS Character INIT []                               // (01, 02) CSTs do PIS são mutuamente exclusivas só pode existir um tipo
   VAR cCstPisqtd              AS Character INIT []                               // (03)
   VAR cCstPisnt               AS Character INIT []                               // (04, 05, 06, 07, 08, 09)
   VAR cCstPisoutro            AS Character INIT []                               // (49, 50, 51, 52, 53, 54, 55, 56, 60, 61, 62, 63, 64, 65, 66, 67, 70, 71, 72, 73, 74, 75, 98, 99)
   VAR cCstCofins              AS Character INIT []                               // (01, 02) CSTs do Cofins são mutuamente exclusivas só pode existir um tipo                 
   VAR cCstCofinsqtd           AS Character INIT []                               // (03)                                                                                            
   VAR cCstCofinsnt            AS Character INIT []                               // (04, 05, 06, 07, 08, 09)                                                                        
   VAR cCstCofinsoutro         AS Character INIT []                               // (49, 50, 51, 52, 53, 54, 55, 56, 60, 61, 62, 63, 64, 65, 66, 67, 70, 71, 72, 73, 74, 75, 98, 99)
   VAR nBcPis                  AS Num       INIT 0
   VAR nAlPis                  AS Num       INIT 0
   VAR nVpis                   AS Num       INIT 0
   VAR nBcCofins               AS Num       INIT 0
   VAR nAlCofins               AS Num       INIT 0
   VAR nVCofins                AS Num       INIT 0

   // Tag total - Grupo W - Total da NFe
   VAR nVbc_t                  AS Num       INIT 0
   VAR nVicms_t                AS Num       INIT 0
   VAR nVicmsdeson_t           AS Num       INIT 0
   VAR nVfcpufdest_t           AS Num       INIT 0
   VAR nVicmsufdest_t          AS Num       INIT 0
   VAR nVicmsufremet_t         AS Num       INIT 0
   VAR nVfcp_t                 AS Num       INIT 0
   VAR nVbcst_t                AS Num       INIT 0
   VAR nVst_t                  AS Num       INIT 0
   VAR nVfcpst_t               AS Num       INIT 0
   VAR nVfcpstret_t            AS Num       INIT 0
   VAR nVSeg_t                 AS Num       INIT 0
   VAR nVii_t                  AS Num       INIT 0
   VAR nVipi_t                 AS Num       INIT 0
   VAR nVipidevol_t            AS Num       INIT 0       
   VAR nVpis_t                 AS Num       INIT 0
   VAR nVCofins_t              AS Num       INIT 0
   VAR nMonoBas                AS Num       INIT 0
   VAR nMonoAliq               AS Num       INIT 0
                                                                                  // ICMS Monofasico proprio - CST 02/15/71 (NT 2024.001) ***
   VAR nQbcmono                AS Num       INIT 0                                // por item: qBCMono
   VAR nAdremicms              AS Num       INIT 0                                // por item: adRemICMS (R$/unid)
   VAR nVicmsmono              AS Num       INIT 0                                // por item: vICMSMono
   VAR nQbcmono_t              AS Num       INIT 0                                // totalizador ICMSTot: qBCMono
   VAR nVicmsmono_t            AS Num       INIT 0                                // totalizador ICMSTot: vICMSMono
                                                                                  // ICMS Monofasico com retencao - CST 15 ***
   VAR nQbcmonoreten           AS Num       INIT 0                                // por item: qBCMonoReten
   VAR nAdremicmsreten         AS Num       INIT 0                                // por item: adRemICMSReten (R$/unid)
   VAR nVicmsmonoreten         AS Num       INIT 0                                // por item: vICMSMonoReten
   VAR nQbcmonoreten_t         AS Num       INIT 0                                // totalizador ICMSTot: qBCMonoReten
   VAR nVicmsmonoreten_t       AS Num       INIT 0                                // totalizador ICMSTot: vICMSMonoReten
   VAR nVprod_t                AS Num       INIT 0
   VAR nVFrete_t               AS Num       INIT 0
   VAR nVDesc_t                AS Num       INIT 0
   VAR nVipidevol              AS Num       INIT 0
   VAR nVOutro_t               AS Num       INIT 0
   VAR nVnf                    AS Num       INIT 0
   VAR nVtottrib               AS Num       INIT 0                                // Grupo M
   VAR nVtottribt              AS Num       INIT 0                                // Grupo Totais
   VAR lVtottrib               AS Logical   INIT .T.                              // Variável para permitir ou não informar os valores dos tributos na informação adicional dos itens 
   VAR vProdLiqTot             AS Num       INIT 0                                // Soma dos valores líquidos dos produtos ou serviços, sem a ienclusão de tributos.  // Nota Técnica 2026.008 - Versão 1.00  
   VAR vProdLiqTot_t           AS Num       INIT 0                                // Nota Técnica 2026.008 - Versão 1.00  

   // Tag Grupo NB. ICMS Previsto no Pagamento Antecipado                         // Grupo utilizado exclusivamente em cenários específicos de pagamento antecipado para auxiliar na correta tributação do IBS e da CBS: - tpNFDebito = 06-Pagamento antecipado; - tpOperGov = 4-Recebimento do pagamento com fornecimento posterior.  
   VAR vICMSPrevisto           AS Num       INIT 0                                // Valor do ICMS que incidirá no momento do fornecimento futuro. Observação 1: Em cenários onde não haverá valor de ICMS devido no fornecimento, informar 0. // Nota Técnica 2026.008 - Versão 1.00   

   // Tag transp - Grupo X
   VAR cModFrete               AS Character INIT [] 
   VAR cXnomet                 AS Character INIT [] 
   VAR cCnpjt                  AS Character INIT [] 
   VAR cIet                    AS Character INIT [] 
   VAR cXEndert                AS Character INIT [] 
   VAR cXmunt                  AS Character INIT [] 
   VAR cUft                    AS Character INIT [] 
   VAR cPlaca                  AS Character INIT [] 
   VAR cUfplacat               AS Character INIT [] 
   VAR cRntc                   AS Character INIT [] 
   VAR nQvol                   AS Num       INIT 0
   VAR cEsp                    AS Character INIT [] 
   VAR cMarca                  AS Character INIT [] 
   VAR cNvol                   AS Character INIT [] 
   VAR nPesol                  AS Num       INIT 0
   VAR nPesob                  AS Num       INIT 0

   // Tag cobr - Grupo Y - SubGrupos fat, dup
   VAR cNfat                   AS Character INIT [] 
   VAR nVorigp                 AS Num       INIT 0
   VAR nVdescp                 AS Num       INIT 0
   VAR nVliqup                 AS Num       INIT 0
   VAR cNDup                   AS Character INIT [] 
   VAR dDvencp                 AS Date      INIT CToD( [] )
   VAR nVdup                   AS Num       INIT 0

   // Tag Pag - Grupo YA. Informações de Pagamento
   VAR cIndPag                 AS Character INIT []
   VAR cTpag                   AS Character INIT [] 
   VAR cXpag                   AS Character INIT [] 
   VAR nVpag                   AS Num       INIT 0
   VAR nVtroco                 AS Num       INIT 0
   VAR nTpintegra              AS Int       INIT 0                                // 1=Pagamento integrado com o sistema de automação da empresa (Ex.: equipamento TEF, Comércio Eletrônico) | 2= Pagamento não integrado com o sistema de automação da empresa 
   VAR cCnpjpag                AS Character INIT [] 
   VAR cTband                  AS Character INIT [] 
   VAR cAut                    AS Character INIT [] 

   // Tag infAdic - Grupo Z - informações Fisco / Complementar
   VAR lComplementar           AS Logical   INIT .F.
   VAR nVIcmsSufDest           AS Num       INIT 0
   VAR nVIcmsSufRemet          AS Num       INIT 0
   VAR cCodDest                AS Character INIT [] 
   VAR cInfcpl                 AS Character INIT []                               // Grupo Z - infCpl
   VAR cInfFisc                AS Character INIT []                               // Grupo Z - infAdFisco

   // TAG exporta - Grupo ZA - Configuracoes para EXPORTACAO CFOP com início "7"  // Colaboração Rubens Aluotto - 16/06/2025
   VAR cUfSaidapais            AS Character INIT [] 
   VAR cXlocexporta            AS Character INIT [] 
   VAR cXlocdespacho           AS Character INIT [] 

   // Tag infRespTec - Grupo ZD - responsável técnico
   VAR cRespcnpj               AS Character INIT [] 
   VAR cRespNome               AS Character INIT [] 
   VAR cRespemail              AS Character INIT [] 
   VAR cRespfone               AS Character INIT [] 

   // Grupos novos/avancados NT RTC/CNPJ alfa/PAA
   VAR aPagAntecipadoRef       AS Array     INIT {}
   VAR nVitemRtc               AS Num       INIT 0
   VAR nVitemRtc_t             AS Num       INIT 0
   VAR cDfeRefChave            AS Character INIT []
   VAR nDfeRefItem             AS Num       INIT 0
   VAR cAgropecuarioXml        AS Character INIT []
   VAR cInfPaaXml              AS Character INIT []

   // Configuração Básica de Indicadores da RTC para Classtrib
   VAR cTipoDeAliquota         AS Character INIT [1]                              // 1 - Padrão, 2 - Uniforme setorial, 3 - Uniforme nacional (referência), 4 - Fixa, 5 - Sem alíquota, 6 - Uniforme setorial
   VAR cPredibs                AS Character INIT []                               // [], "30", "40", "50", "60", "70", "80", "100"
   VAR cPredcbs                AS Character INIT []                               // [], "30", "40", "50", "60", "70", "80", "100"
   VAR cInd_RedutorBC          AS Character INIT []                               // [], "S", "N"
   VAR cInd_gTribRegular       AS Character INIT []                               // [], "0", "1"
   VAR cInd_CredPres           AS Character INIT []                               // [], "1"
   VAR cIndMono                AS Character INIT []                               // [], "0", "1"
   VAR cIndMonoReten           AS Character INIT []                               // [], "0", "1"
   VAR cIndMonoRet             AS Character INIT []                               // [], "0", "1"
   VAR cIndMonoDif             AS Character INIT []                               // [], "0", "1"
   VAR cCredito_para           AS Character INIT []                               // 1 - [], 2 - Fornecedor, 3 - Adquirente. Crédito Presumido de IBS\nArt. 447. Fica concedido ao contribuinte sujeito ao regime regular do IBS e habilitado nos termos do art. 442 desta Lei Complementar crédito presumido de IBS relativo à aquisição de bem material industrializado de origem nacional contemplado pela redução a zero da alíquota do IBS nos termos do art. 445 desta Lei Complementar,
                                                                                  // 4 - Adquirente. Art. 168. Alíquota fixa por produto,
                                                                                  // 5 - Adquirente. UTILIZADO SOMENTE NA VENDA, É O ÚNICO CASO.  Art. 171. Fase de transição e após da transição,
                                                                                  // 6 - Adquirente. Art. 168.  cCredPres 1,
                                                                                  // 7 - Fornecedor: única situação: Regime automotivo - projetos incentivados, observado o art. 312 da Lei Complementar nº 214, de 2025.  cCredPress 5",

   // TAG is - Reforma tributária
   VAR cClasstribis            AS Character INIT [] 
   VAR nVbcis                  AS Num       INIT 0
   VAR nVis                    AS Num       INIT 0
   VAR nPisis                  AS Num       INIT 0
   VAR nPisespec               AS Num       INIT 0
   VAR cUtrib_is               AS Character INIT [] 
   VAR nQtrib_is               AS Num       INIT 0

   // TAG Ibscbs - Reforma tributária
   VAR cCclasstrib             AS Character INIT []                                                                     // Código da Classificação Tributária do IBS/CBS                                                                                             
   VAR nVbcibs                 AS Num       INIT 0                                                                      // Valor da Base de cálculo comum a IBS/CBS                                                                                                  
   VAR nPibsuf                 AS Num       INIT 0.05 // 0.1                              // fixo para 2026 depois vai mudar    // Alíquota do IBS Estadual                                                                                                                  
   VAR nPdifgibuf              AS Num       INIT 0                                                                      // Percentual de diferimento                                                                                                                 
   VAR nVdevtribgibuf          AS Num       INIT 0                                                                      // Valor do diferimento                                                                                                                      
   VAR nPredaliqgibuf          AS Num       INIT 0                                                                      // Percentual da redução de Alíquota do cClassTrib                                                                                                                                             7  Valor do tributo devolvido. No fornecimento de energia elétrica, água, esgoto e gás natural e em outras hipóteses definidas no regulamento
   VAR nVibsuf                 AS Num       INIT 0                                                                      // Valor do IBS de competência da UF                                                                                                                                   
   VAR nPibsmun                AS Num       INIT 0.05 // 0                                                                      // Alíquota do IBS Municipal                                                                                                                               
   VAR nPdifgibsmun            AS Num       INIT 0                                                                      // Percentual de diferimento                                                                                                                               
   VAR nVcbop                  AS Num       INIT 0                                                                      //                                                                                                                                     
   VAR nVdevtribgibsmun        AS Num       INIT 0                                                                      //                                                                                                                           
   VAR nPredaliqibsmun         AS Num       INIT 0                                                                      // Percentual da redução de Alíquota do cClassTrib                             
   VAR nVibsmun                AS Num       INIT 0                                                                      // Valor do IBS de competência do município                                                                                                                   
   VAR nPcbs                   AS Num       INIT 10.4 //0.9                              // fixo para 2026 depois vai mudar    // Alíquota da CBS                                                                                                                                            
   VAR nPpDifgcbs              AS Num       INIT 0                                                                      // Percentual de diferimento                                                                                                                                                                                                                                            
   VAR nVcbsopgcbs             AS Num       INIT 0                                                                      // Valor do diferimento                                                                                                                                     
   VAR nVdevtribgcbs           AS Num       INIT 0                                                                      // Valor da CBS devolvida. No fornecimento de energia elétrica, água, esgoto e gás natural e em outras hipóteses definidas no regulamento                   
   VAR nPredaliqgcbs           AS Num       INIT 0                                                                      // Percentual da redução de Alíquota do cClassTrib                                                                                                          
   VAR nVcbs                   AS Num       INIT 0                                                                      // Valor da CBS                                                                                                                                             
   VAR nVibs_c                 AS Num       INIT 0                                // tag gTransfCred                    // 
   VAR nVcbs_c                 AS Num       INIT 0                                // tag gTransfCred                    // 
   VAR cCclasstribreg          AS Character INIT []                                                                     // Código da Classificação Tributária do IBS/CBS                                                                                             
   VAR nPaliqefetregibsuf      AS Num       INIT 0                                                                      // Alíquota efetiva da UF Informado a Alíquota caso não cumprida a condição resolutória/suspensiva                                                          
   VAR nVtribregibsuf          AS Num       INIT 0                                                                      // Informado como seria o valor do Tributo da UF caso não cumprida a condição resolutória/suspensiva                                                        
   VAR nPaliqefetregibsMun     AS Num       INIT 0                                                                      // Alíquota efetiva do Município Informado a Alíquota caso não cumprida a condição resolutória/suspensiva                                                   
   VAR nVtribregibsMun         AS Num       INIT 0                                                                      // Informado como seria o valor do Tributo do Município caso não cumprida a condição resolutória/suspensiva                                                 
   VAR nPaliqefetregcbs        AS Num       INIT 0                                                                      // Alíquota efetiva da CBS Informado a Alíquota caso não cumprida a condição resolutória/suspensiva                                                         
   VAR nVtribregcbs            AS Num       INIT 0                                                                      // Informado como seria o valor do Tributo CBS caso não cumprida a condição resolutória/suspensiva                                                          
   VAR cCredPresgibs           AS Character INIT []                                                                     // Código do Crédito Presumido (ver Tabela)                                                                                                                 
   VAR nPcredpresgibs          AS Num       INIT 0                                                                      // Percentual de crédito presumido                                                                                                                          
   VAR nVcredpresgibs          AS Num       INIT 0                                                                      // Valor do crédito presumido                                                                                                                               
   VAR cCredPrescbs            AS Character INIT []                                                                     // Código do Crédito Presumido (ver Tabela)                                                                                                                 
   VAR nPcredprescbs           AS Num       INIT 0                                                                      // Percentual de crédito presumido                                                                                                                          
   VAR nVcredprescbs           AS Num       INIT 0                                                                      // Valor do crédito presumido                                                                                                                 
   VAR nVissqn                 AS Num       INIT 0                                                                      //   
   VAR nVServs                 AS Num       INIT 0                                                                      //   
   VAR nVfcp                   AS Num       INIT 0                                                                      // 
   VAR cIndAlcZfmCbs           AS Character INIT []                                                                     // indicador ZFM/ALC
   VAR nVcredPresZfm           AS Num       INIT 0 

   // Tag ISTot - Reforma tributária
   VAR nVis_t                  AS Num       INIT 0
   VAR nVbcibscbs_t            AS Num       INIT 0
   VAR nVdifgibsuf_t           AS Num       INIT 0
   VAR nVdevtribgibsuf_t       AS Num       INIT 0
   VAR nVibsufgibsuf_t         AS Num       INIT 0
   VAR nVdDifgibsmun_t         AS Num       INIT 0
   VAR nVdevtribgibsmun_t      AS Num       INIT 0
   VAR nVibsmungibsmun_t       AS Num       INIT 0
   VAR nVibsgibs_t             AS Num       INIT 0
   VAR nVcredpresgibs_t        AS Num       INIT 0
   VAR nVcredprescondsuscbs    AS Num       INIT 0
   VAR nVcredprescondsuscbs_t  AS Num       INIT 0
   VAR nVcredprescondsusibs    AS Num       INIT 0
   VAR nVcredprescondsusibs_t  AS Num       INIT 0
   VAR nVdifgcbs_t             AS Num       INIT 0
   VAR nVdevtribgcbs_t         AS Num       INIT 0
   VAR nVcbsgcbs_t             AS Num       INIT 0
   VAR nVcredprescbs_t         AS Num       INIT 0
   VAR nVnftot                 AS Num       INIT 0
   VAR nvIBSMono_t             AS Num       INIT 0
   VAR nvCBSMono_t             AS Num       INIT 0
   VAR nvIBSMonoReten_t        AS Num       INIT 0
   VAR nvCBSMonoReten_t        AS Num       INIT 0
   VAR nvIBSMonoRet_t          AS Num       INIT 0
   VAR nvCBSMonoRet_t          AS Num       INIT 0

   // Tag gIBSCBSMono  - Reforma tributária
   VAR nQbcmono                AS Num       INIT 0
   VAR nAdremibs               AS Num       INIT 0
   VAR nAdremcbs               AS Num       INIT 0
   VAR nVibsmono               AS Num       INIT 0
   VAR nVcbsmono               AS Num       INIT 0
   VAR nQbcmonoreten           AS Num       INIT 0
   VAR nAdremibsreten          AS Num       INIT 0
   VAR nVibsmonoreten          AS Num       INIT 0
   VAR nAdremcbsreten          AS Num       INIT 0
   VAR nVcbsmonoreten          AS Num       INIT 0
   VAR nQbcmonoret             AS Num       INIT 0
   VAR nAdremibsret            AS Num       INIT 0
   VAR nVibsmonoret            AS Num       INIT 0
   VAR nAdremcbsret            AS Num       INIT 0
   VAR nVcbsmonoret            AS Num       INIT 0
   VAR nPdifibs                AS Num       INIT 0 
   VAR nVibsmonodif            AS Num       INIT 0
   VAR nPdifcbs                AS Num       INIT 0
   VAR nVcbsmonodif            AS Num       INIT 0
   VAR nVtotibsmonoItem        AS Num       INIT 0
   VAR nVtotcbsmonoItem        AS Num       INIT 0

   // ---- ide ------------------------------------------------------------
   VAR cAbiVersao              AS Character INIT [1.00]      // TVerNFeABI
   VAR cAbiModOper             AS Character INIT [01]        // gModNat/modOper
   VAR cAbiNatOper             AS Character INIT [01]        // gModNat/natOper
   VAR cAbiDetOper             AS Character INIT []          // gModNat/detOper (opcional)
   VAR cAbiNSiteAutoriz        AS Character INIT [0]         // nSiteAutoriz
   VAR aAbiNFref               AS Array     INIT {}          // NFref (0-500)

   // ---- emit -----------------------------------------------------------
   VAR aAbiEnderEmit           AS Array     INIT {}
   VAR cAbiTpEmit              AS Character INIT [01]        // 01..10 ou 99

   // ---- transmit / adquirente / autXML ---------------------------------
   VAR aAbiTransmit            AS Array     INIT {}          // 1-99
   VAR aAbiAdquirente          AS Array     INIT {}          // 1-99
   VAR aAbiAutXml              AS Array     INIT {}          // 0-10

   // ---- imovel ---------------------------------------------------------
   VAR cAbiImovTipo            AS Character INIT [1]         // 1=urbano 2=rural
   VAR cAbiImovCib             AS Character INIT []
   VAR cAbiImovIndIptu         AS Character INIT []
   VAR cAbiImovNIptu           AS Character INIT []
   VAR cAbiImovIndIncra        AS Character INIT []
   VAR cAbiImovNIncra          AS Character INIT []
   VAR cAbiImovEspecie         AS Character INIT []          // 2 digitos
   VAR cAbiImovXOutrasEsp      AS Character INIT []
   VAR cAbiImovEnquadr         AS Character INIT []          // XSD: 2 digitos, nao 1
   VAR aAbiEnderImovel         AS Array     INIT {}
   VAR cAbiImovObsLocal        AS Character INIT []
   VAR nAbiImovAreaTotal       AS Num       INIT 0
   VAR cAbiImovUArea           AS Character INIT []          // m2 ou ha
   VAR cAbiImovCartorio        AS Character INIT []
   VAR cAbiImovMatricula       AS Character INIT []

   // ---- infOper --------------------------------------------------------
   VAR nAbiPTransImovel        AS Num       INIT 0
   VAR nAbiVTotalOperacao      AS Num       INIT 0
   VAR cAbiIndTorna            AS Character INIT []
   VAR nAbiVTorna              AS Num       INIT 0
   VAR aAbiImovelTorna         AS Array     INIT {}          // XSD: imovelTorna 1-30
   VAR cAbiIndIncorpLote       AS Character INIT []          // XSD: gIncorpLote e 0-1
   VAR cAbiCnpjEmpImob         AS Character INIT []
   VAR cAbiCibObra             AS Character INIT []          // XSD: cCIBObra
   VAR lAbiRedAjuste           AS Logical   INIT .F.
   VAR nAbiVInicial            AS Num       INIT 0
   VAR nAbiVItbi               AS Num       INIT 0
   VAR nAbiVLaudemio           AS Num       INIT 0
   VAR nAbiVContrap            AS Num       INIT 0           // XSD: vContrap (campo unico)
   VAR nAbiVRedAjusteImovel    AS Num       INIT 0
   VAR cAbiIndRedSocial        AS Character INIT []
   VAR nAbiVRedSocial          AS Num       INIT 0           // XSD: vRedSocial do imovel
   VAR nAbiTetoRedSocial       AS Num       INIT 100000
   VAR cAbiTpInstrumento       AS Character INIT []
   VAR cAbiXOutrosInst         AS Character INIT []
   VAR dAbiDtInstrumento       AS Date      INIT CToD( [] )
   VAR cAbiIndIntermed         AS Character INIT []
   VAR aAbiCorretagem          AS Array     INIT {}          // 0-99

   // ---- gInfTrib -------------------------------------------------------
   VAR cAbiTpEnteGov           AS Character INIT []
   VAR nAbiPRedutorGov         AS Num       INIT 0
   VAR cAbiTpOperGov           AS Character INIT []
   VAR lAbiGIbsCbs             AS Logical   INIT .T.
   VAR nAbiVOperacIndiv        AS Num       INIT 0
   VAR nAbiVTornaIndiv         AS Num       INIT 0
   VAR nAbiVRedAjusteIndiv     AS Num       INIT 0
   VAR nAbiVRedSocialIndiv     AS Num       INIT 0
   VAR nAbiPIbsUf              AS Num       INIT 0
   VAR nAbiPRedAliqUf          AS Num       INIT 0
   VAR nAbiPRedAliqMun         AS Num       INIT 0
   VAR nAbiPCbs                AS Num       INIT 0
   VAR nAbiPRedAliqCbs         AS Num       INIT 0
   VAR nAbiVIbsUf              AS Num       INIT 0
   VAR nAbiVIbsMun             AS Num       INIT 0
   VAR nAbiVCbs                AS Num       INIT 0
   VAR lAbiEstornoCred         AS Logical   INIT .F.
   VAR nAbiVIbsEstCred         AS Num       INIT 0
   VAR nAbiVCbsEstCred         AS Num       INIT 0

   // ---- pag / total / infAdic / infRespTec / infNFeSupl ----------------
   VAR aAbiPagImovel           AS Array     INIT {}          // detPagImovel (0-99)
   VAR aAbiPagIncorpLote       AS Array     INIT {}          // detPagIncorpLote (0-99)
   VAR aAbiObsCont             AS Array     INIT {}          // 0-10
   VAR aAbiObsFisco            AS Array     INIT {}          // 0-10
   VAR cAbiUrlChaveHom         AS Character INIT 'https://www.fazenda.pr.gov.br/nfeabi'   // tpAmb=2 - 'Consulta por Chave de Acesso' do Portal NFeABI (ZX03-10)
   VAR cAbiUrlChaveProd        AS Character INIT 'https://www.fazenda.pr.gov.br/nfeabi'   // tpAmb=1 - idem (o QRCode e este endereco + /qrcode)
   VAR cAbiUrlChave            AS Character INIT ''                                                                // opcional: se preenchido, forca o endereco (qualquer ambiente)
   VAR lAbiNomesNT2026 AS Logical INIT .F.     // .T. quando o servidor aceitar nIPTU/indINCRA/nINCRA

   METHOD New()                CONSTRUCTOR
   METHOD fCria_Xml()          
   METHOD fCria_ChaveAcesso()
   METHOD fCria_Ide()
   METHOD fCria_AddNfref()
   METHOD fCria_Compragov()
   METHOD AddPagAntecipadoRef()                                                   // NT RTC
   METHOD SetVItemRtc()                                                           // NT RTC
   METHOD SetDFeReferenciado()                                                    // NT RTC
   METHOD SetAgropecuarioXml()                                                    // NT RTC
   METHOD SetInfPaaXml()                                                          // PAA                                                       // Reforma tributária
   METHOD fCria_Autxml()
   METHOD fCria_Emitente()
   METHOD fCria_Destinatario()
   METHOD fCria_Endereco()                                                        // cTipo = entrega ou retirada
   METHOD fCria_Retirada()                                                        // gerar e manter a compatibilidade com o método endereco
   METHOD fCria_Entrega()                                                         // gerar e manter a compatibilidade com o método endereco
   METHOD fCria_Produto() 
   METHOD fCria_ProdutoIcms()
   METHOD fCria_ProdutoIcms_Na()
   METHOD fCria_ProdutoIpi()
   METHOD fCria_ProdutoPisCofins()
   METHOD fCria_ProdImporta()
   METHOD fCria_ProdExporta()
   METHOD fCria_ProdVeiculo() 
   METHOD fCria_ProdMedicamento()
   METHOD fCria_ProdArmamento()
   METHOD fCria_ProdCombustivel()
   METHOD fCria_ProdutoII()
   METHOD fCria_ProdutoIs()                                                       // Reforma tributária
   METHOD fCria_ProdutoIbscbs()                                                   // Reforma tributária
   METHOD fCria_Totais()
   METHOD fCria_TotaisRtc()                                                       // Reforma tributária
   METHOD fTrata_TribRegular()                                                    // Reforma tributária
   METHOD fTrata_CreditoPresumido()                                               // Reforma tributária
   METHOD fTrata_Diferimento()                                                    // Reforma tributária
   METHOD fTrata_Reducao()                                                        // Reforma tributária
   METHOD fTrata_TributoDevolvido()                                               // Reforma tributária
   METHOD fCria_Gibscbsmono()                                                     // Reforma tributária
   METHOD fCria_Gtransfcredito()                                                  // Reforma tributária
   METHOD fCria_IBSUF()                                                           // Reforma tributária  
   METHOD fCria_IBSMun()                                                          // Reforma tributária
   METHOD fCria_CBS()                                                             // Reforma tributária
   METHOD fCria_Transportadora() 
   METHOD fCria_Cobranca()
   METHOD fCria_Pagamento()
   METHOD fCria_Informacoes() 
   METHOD fCria_Responsavel()
   METHOD fCria_Fechamento()
   METHOD fCria_XmlAbi()
   METHOD fCria_ChaveAcessoAbi()
   METHOD fCria_IdeAbi()
   METHOD fCria_NFrefAbi()
   METHOD fCria_EmitenteAbi()
   METHOD AddTransmitenteAbi()                                                    // cDoc, cNome, nProp, cIndDecl, cIndContrib, aEnder
   METHOD fCria_TransmitentesAbi()
   METHOD AddAdquirenteAbi()                                                      // cDoc, cNome, nPerc, cIndDecl, cIndContrib, aEnder
   METHOD fCria_AdquirentesAbi()
   METHOD fCria_EnderecoAbiAux()                                                  // cTag, aEnder
   METHOD AddAutXmlAbi()                                                          // cDoc
   METHOD fCria_AutXmlAbi()
   METHOD fCria_ImovelAbi()                                                       // cTagGrupo, aImovel
   METHOD AddImovelTornaAbi()                                                     // aImovel
   METHOD AddCorretagemAbi()                                                      // cDoc, cNome, nValor
   METHOD fCria_OperacaoAbi()
   METHOD fCria_GrupoAliqAbi()                                                    // cTag, cTagAliq, nAliq, nRed, cTagValor, nValor
   METHOD fCria_TributacaoAbi()
   METHOD AddPagImovelAbi()                                                       // cTPag, nValor, cDesc
   METHOD AddPagIncorpLoteAbi()                                                   // cTParcela, nParcela, cXParcela
   METHOD fCria_PagamentoAbi()
   METHOD fCria_TotaisAbi()
   METHOD fCria_InformacoesAbi()
   METHOD fCria_SuplementaresAbi()
   METHOD fCria_FechamentoAbi()
   METHOD fCalcula_Abi()
   METHOD fCria_EventoPagParcelaAbi()                                             // nOriginal, nAcrescimos, dPagto

   METHOD fRetiraSinal()                                                          // cStr , cEliminar
   METHOD fRetiraAcento()                                                         // cStr 
   METHOD XmlTag()                                                                // cTag, xValue, nDecimals, lConvert
   METHOD DateXml()                                                               // dDate
   METHOD StringXML()                                                             // cTexto
   METHOD DateTimeXml()                                                           // dDate, cTime, cUF, lUTC, cUserTimeZone
   METHOD DomingoDePascoa()                                                       // nAno
   METHOD TercaDeCarnaval()                                                       // nAno
   METHOD HorarioVeraoInicio()                                                    // nAno
   METHOD HorarioVeraoTermino()                                                   // nAno
   METHOD CalculaDigito()                                                         // cNumero, cModulo
   METHOD SoNumero()                                                              // cTxt
   METHOD SoNumeroCnpj()                                                          // cTxt
   METHOD LimpaPropriedadesImposto()                                              // Jair  Barreto
   METHOD fCertificadoNative()
   METHOD fCertificadoPfx()                                                       // cCertificadoArquivo, cCertificadoSenha
   METHOD fBuscaCertificado()                                                     // cNomeCertificado, @dValidFrom, @dValidTo
   METHOD fAssinaRpsSp()                                                          // cTexto, cSerial
   METHOD fConsultaGTIN()                                                         // cGtin
   METHOD ExtraiTag()                                                             // cXml, cTag
   METHOD ExtraiTagsRepetidas()                                                   // cXml, cTag
   METHOD fConsultaCNPJ()                                                         // cCnpj
   METHOD fEnviaRequisicao()                                                      // cMetodo, cUrl, cDados, lUsaCertificado
ENDCLASS

* ---------------> Metodo para inicializar a criação da Classe <-------------- *
METHOD New()
   ::cXml:= []
Return Self

* ---------------> Metodo para inicializar a criação do XML <----------------- *
METHOD fCria_Xml()
   ::fCria_ChaveAcesso()

   ::cXml+= '<NFe xmlns="http://www.portalfiscal.inf.br/nfe">'
   ::cXml+= '<infNFe versao="' + ::cVersao + '" Id="NFe' + ::cId + '">'
Return (Nil)

* --------------> Metodo para gerar a chave de acesso da NFe <---------------- *
METHOD fCria_ChaveAcesso()
   Local dEmi:= Iif( Empty( ::dDataE ), Date(), ::dDataE ), cKey:= PadL( AllTrim( ::cUf ), 2, [0] )

   cKey+= SubStr( DToS( dEmi ), 3, 4 )                                    // AAMM da EMISSAO
   cKey+= ::SoNumeroCnpj( ::cCnpj )
   cKey+= Iif( !( ::cModelo $ [55_65] ), [55], Left( ::cModelo, 2 ) ) + PadL( ::cSerie, 3, [0] )
   cKey+= PadL( ::cNf, 9, [0] )
   cKey+= Iif( !( ::cTpemis $ [1_2_3_4_5_6_7_9] ), [1], Left( ::cTpemis, 1 ) )
   cKey+= PadL( ::cNrdoc, 8, [0] )

   If Len(cKey) # 43
      ::cId:= []
      Return (::cId)
   EndIf
Return ( ::cId:= cKey + ::CalculaDigito( cKey, [11] ) )

* ------------> Metodo para gerar a tag de identificação da NFe <------------- *
METHOD fCria_Ide()
   ::cXml+= "<ide>"                                                                                                              // Início da TAG (ide)
          ::cXml+= ::XmlTag( "cUF"    , Left(::cUf, 2))                                                                          // UF do Emitente no caso SP = 35
          ::cXml+= ::XmlTag( "cNF"    , Padl(Alltrim(::cNrdoc), 8, [0]))                                                         // Controle da Nota ou número do pedido
          ::cXml+= ::XmlTag( "natOp"  , Left(::cNatop, 60))                                                     // Natureza da operação
          ::cXml+= ::XmlTag( "mod"    , Iif(!(::cModelo $ [55_65]), [55], Left(::cModelo, 2)))                                   // Modelo do Documento 55 - Nfe ou 65 Nfce
          ::cXml+= ::XmlTag( "serie"  , Iif(Empty(::cSerie), [1], Left(::cSerie, 3)))                                            // Série 
          ::cXml+= ::XmlTag( "nNF"    , Left(::cNf, 9))                                                                          // Número da Nota Fiscal
          ::cXml+= ::XmlTag( "dhEmi"  , ::DateTimeXml(::dDataE, ::cTimeE))                                                       // Data Emissão Formato yyyy-mm-dd

          If !Empty(::dDataS)
             If ::cModelo # [65]
                ::cXml+= ::XmlTag( "dhSaiEnt" , ::DateTimeXml(::dDataS, ::cTimeS))                                                // Data da saída da mercadoria
             EndIf 
          EndIf  

          If !Empty(::dDPrevEntrega)
             ::cXml+= ::XmlTag( 'dPrevEntrega', Dtos(::dDPrevEntrega)) // YYYY-MM-DD via XmlTag
          EndIf
 
          ::cXml+= ::XmlTag( "tpNF"     , Iif(!(::cTpNf $ [0_1]), [0], Left(::cTpNf, 1)))                                        // Tipo de Emissão da NF  0 - Entrada, 1 - saída, 2 - saída-Devolução, 3 - saída-Garantia
          ::cXml+= ::XmlTag( "idDest"   , Iif(!(::cIdest $ [1_2_3]), [1], Left(::cIdest, 1)))                                    // Identificador de Local de destino da operação (1 - Interna, 2 - Interestadual, 3 - Exterior)
          ::cXml+= ::XmlTag( "cMunFG"   , Left(::cMunfg, 7))                                                                     // IBGE do Emitente

          If ::cIndpres == [5]                                                                                                   
             ::cXml+= ::XmlTag( "cMunFGIBS", Left(::cMunfg, 7))                                                                  // Informar o município de ocorrência do fato gerador do fato gerador do IBS / CBS. Campo preenchido somente quando “indPres = 5 (operação presencial, fora do estabelecimento)”, e não tiver endereço do destinatário (Grupo: E05) ou Local de entrega (Grupo: G01).
          EndIf 

          If ::cModelo == [65]
             ::cXml+= ::XmlTag( "tpImp" , Iif(!(::cTpimp $ [4_5]), [4], Left(::cTpimp, 1))) 
          Elseif ::cModelo == [55]
             ::cXml+= ::XmlTag( "tpImp" , Iif(!(::cTpimp $ [0_1_2_3_6]), [1], Left(::cTpimp, 1)))                                // Tipo de Impressão 0 - Sem geração de DANFE; 1 - DANFE normal, Retrato; 2 - DANFE normal, Paisagem; 3 - DANFE Simplificado; 6 - DANFE Simplificado Tipo 2
          EndIf 

          ::cXml+= ::XmlTag( "tpEmis"   , Iif(!(::cTpemis $ [1_2_3_4_5_6_7_9]), [1], Left(::cTpemis, 1)))                        // 1=Emissão normal (não em contingência); 2=Contingência FS-IA, com impressão do DANFE em Formulário de Segurança - Impressor Autônomo; 3=Contingência SCAN (Sistema de Contingência do Ambiente Nacional); *Desativado * NT 2015/002 4=Contingência EPEC (Evento Prévio da Emissão em Contingência); 5=Contingência FS-DA, com impressão do DANFE em Formulário de Segurança - Documento Auxiliar; 6=Contingência SVC-AN (SEFAZ Virtual de Contingência do AN); 7=Contingência SVC-RS (SEFAZ Virtual de Contingência do RS); 9=Contingência off-line da NFC-e;
          ::cXml+= ::XmlTag( "cDV"      , Right(::cId, 1))                                                                       // Dígito da Chave de Acesso
          ::cXml+= ::XmlTag( "tpAmb"    , Iif(Empty(::cAmbiente), [2], Left(::cAmbiente, 1)))                                    // Identificação do Ambiente  1 - Produção,  2 - Homologação

          If ::cModelo == [65]
             ::cXml+= ::XmlTag( "finNFe", [1])                                                                                   // 1 - NF-e normal; 2 - NF-e complementar; 3 - NF-e de ajuste; 4 - Devolução de mercadoria; 5 - Nota de crédito; 6 - Nota de débito
          Elseif ::cModelo == [55]
             ::cXml+= ::XmlTag( "finNFe", Iif(!(::cFinnfe $ [1_2_3_4_5_6]), [1], Left(::cFinnfe, 1)))                            // 1 - NF-e normal; 2 - NF-e complementar; 3 - NF-e de ajuste; 4 - Devolução de mercadoria; 5 - Nota de crédito; 6 - Nota de débito
          EndIf 

          If ::cFinnfe == [6]                                                                                                    // Nota de Débito
             ::cXml+= ::XmlTag( "tpNFDebito"  , Iif(!(::cTpNfdebito $ [01_02_03_04_05_06_07_08]), [01], Left(::cTpNfdebito, 2)))    // 01=Transferência de créditos para Cooperativas; 02=Anulação de Crédito por saídas Imunes/Isentas; 03=Débitos de notas fiscais não processadas na apuração; 04=Multa e juros; 05=Transferência de crédito de sucessão; 06=Pagamento antecipado; 07=Perda em estoque                                                      
          Elseif ::cFinnfe == [5]                                                                                                // Nota de Crédito
             ::cXml+= ::XmlTag( "tpNFCredito" , Iif(!(::cTpNfcredito $ [01_02_03_04_05_06]), [01]     , Left(::cTpNfcredito, 2)))   // 01 = Multa e juros; 02 = Apropriação de crédito presumido de IBS sobre o saldo devedor na ZFM (art. 450, § 1º, LC 214/25); 03 = Retorno 
          EndIf 

          If ::cAmbiente == [2] .and. ::cModelo == [65]
             ::cXml+= ::XmlTag( "indFinal" , [1])                                                                                // Indica operação com consumidor final (0 - não ; 1 - Consumidor Final)
          Else
             ::cXml+= ::XmlTag( "indFinal" , Iif(!(::cIndfinal $ [0_1]), [0], Left(::cIndfinal, 1)))                             // Indica operação com consumidor final (0 - não ; 1 - Consumidor Final)
          EndIf 

          ::cXml+= ::XmlTag( "indPres"  , Iif(!(::cIndpres $ [0_1_2_3_4_5_9]), [0], Left(::cIndpres, 1)))                        // Indicador de Presença do comprador no estabelecimento comercial no momento da operação.
                                                                                                                                 // 1 - operação presencial;
                                                                                                                                 // 2 - não presencial, internet;
                                                                                                                                 // 3 - não presencial, tele-atendimento;
                                                                                                                                 // 4 - NFC-e entrega em domicílio;
                                                                                                                                 // 5 - operação presencial, fora do estabelecimento; (incluído NT2016.002)
                                                                                                                                 // 9 - não presencial, outros.
          If !(::cIndpres $ [0_1_5])                                                                                             // Se Informado indicativo de presença, tag: indPres, DIFERENTE de 2, 3, 4 ou 9 – Proibido o preenchimento do campo Indicativo do Intermediador (tag: indIntermed)
             ::cXml+= ::XmlTag( "indIntermed" , Iif(!(::cIndintermed $ [0_1]), [0], Left(::cIndintermed, 1)))                    // Indicador de intermediador/marketplace, 0 - operação sem intermediador (em site ou plataforma própria), 1 - operação em site ou plataforma de terceiros (intermediadores/marketplace)
          EndIf 

          If !Empty(::cIndop)
             ::cXml+= ::XmlTag( 'cIndOp' , Left(::cIndop, 6))
          EndIf

          ::cXml+= ::XmlTag( "procEmi"   , Iif(!(::cProcemi $ [0_1_2_3_4]), [1], Left(::cProcemi, 1)))                           // 0 - emissão de NF-e com aplicativo do contribuinte;
                                                                                                                                 // 1 - emissão de NF-e avulsa pelo Fisco;
                                                                                                                                 // 2 - emissão de NF-e avulsa, pelo contribuinte com seu certificado digital, através do site do Fisco;
                                                                                                                                 // 3 - emissão NF-e pelo contribuinte com aplicativo fornecido pelo Fisco.
                                                                                                                                 // 4 - PAA = Provedor de Assinatura e Autorização         
          ::cXml+= ::XmlTag( "verProc"   , Left(::cVerproc, 20))                                                                 // Informar a versão do aplicativo emissor de NF-e.

          If ::cTpemis # [1]                                                                                                     // 1 - Emissão normal (não em contingência
             ::cXml+= ::XmlTag( "dhCont" , ::DateTimeXml(::dDhcont, ::cTimeE))                                                   // Data-hora contingência       FSDA - tpEmis = 5
             ::cXml+= ::XmlTag( "xJust"  , Left(::cXjust, 256))                                                                  // Justificativa contingência   FSDA - tpEmis = 5
          EndIf 

          ::fCria_Compragov()

          If Len(::aPagAntecipadoRef) > 0
             ::cXml+= "<gPagAntecipado>"
             AEval(::aPagAntecipadoRef, {| cRef | ::cXml+= ::XmlTag( "refNFe", Left(::SoNumeroCnpj(cRef), 44)) })
             ::cXml+= "</gPagAntecipado>"
          EndIf
   ::cXml+= "</ide>"
Return (Nil)

* -----------------> Metodo para gerar         AS referências da NF <----------------- *
METHOD fCria_AddNfref()                                                                                                          // Marcelo Brigatti
   If !Empty(::cRefnfe) .and. ::cModelo == [55] .and. (::cFinnfe == [2] .or. ::cFinnfe == [4])
      If "</ide><NFref>" $ ::cXml
         ::cXml:= StrTran(::cXml, "</ide><NFref>", "<NFref>")
      EndIf 

      If "</NFref></ide>" $ ::cXml
         ::cXml:= StrTran(::cXml, "</NFref></ide>", "</NFref>")  
      EndIf 

      If "</ide>" $ ::cXml
         ::cXml:= StrTran(::cXml, "</ide>", [])
      EndIf 

      ::cXml+= "<NFref>"
             ::cXml+= ::XmlTag("refNFe" , Left(::fRetiraSinal(::cRefnfe), 44))
      ::cXml+= "</NFref>"

      ::cXml+= "</ide>"
   EndIf 
Return (Nil)

* ------------------> Metodo para gerar a tag gCompragov <-------------------- *
METHOD fCria_Compragov()
   If ::cModelo == [55]
      If !Empty(::cTpcompragov)
         ::cXml+= "<gCompraGov>"                                                                                                    
                ::cXml+= ::XmlTag( "tpCompraGov" , Iif(!(::cTpcompragov $ [1_2_3_4]), [1], Left(::cTpcompragov, 1)))                // 1=União 2=Estado 3=Distrito Federal 4=Município
                ::cXml+= ::XmlTag( "pRedutor"    , ::nPredutor, 4)                            
         ::cXml+= "</gCompraGov>"
      EndIf
   EndIf                                                                             
Return (Nil)

* -------------> Metodo para adicionar NF-e de pagamento antecipado <--------- *
METHOD AddPagAntecipadoRef(cChave)
   hb_Default(@cChave, [])
   If !Empty(cChave)
      AAdd(::aPagAntecipadoRef, cChave)
   EndIf
Return (Self)

* -------------> Metodo para informar vItem da Reforma Tributaria <----------- *
METHOD SetVItemRtc(nValor)
   hb_Default(@nValor, 0)
   ::nVitemRtc := nValor
Return (Self)

* -------------> Metodo para referenciar item de outro DFe <------------------ *
METHOD SetDFeReferenciado(cChaveAcesso, nItem)
   hb_Default(@cChaveAcesso, [])
   hb_Default(@nItem, 0)
   ::cDfeRefChave := cChaveAcesso
   ::nDfeRefItem  := nItem
Return (Self)

* -------------> Metodo para informar grupo agropecuario bruto <-------------- *
METHOD SetAgropecuarioXml(cXml)
   hb_Default(@cXml, [])
   ::cAgropecuarioXml := cXml
Return (Self)

* -------------> Metodo para informar grupo infPAA bruto <-------------------- *
METHOD SetInfPaaXml(cXml)
   hb_Default(@cXml, [])
   ::cInfPaaXml := cXml
Return (Self)

* -----------------> Metodo para gerar a tag do emitente <-------------------- *
METHOD fCria_Emitente()
   ::cXml+= "<emit>"                                                                                                             // Início da TAG (emit)
          ::cXml+= ::XmlTag( "CNPJ"  , Left(::SoNumeroCnpj(::cCnpj), 14))                                                        // CNPJ do Emitente
          ::cXml+= ::XmlTag( "xNome" , Left(::cXnomee, 60))                                                                      // Razão Social emitente

          If !Empty(::cXfant)
             ::cXml+= ::XmlTag( "xFant" , Left(::cXfant, 60))                                                                    // Nome Fantasia Emitente
          EndIf 

          ::cXml+= "<enderEmit>"
                 ::cXml+= ::XmlTag( "xLgr"    , Left(::cXlgre, 60))                                                              // Endereço Emitente
                 ::cXml+= ::XmlTag( "nro"     , Left(::cNroe, 60))                                                               // Número do Endereço do Emitente

                 If !Empty(::cXcple)
                    ::cXml+= ::XmlTag( "xCpl" , Left(::cXcple, 60))
                 EndIf 

                 ::cXml+= ::XmlTag( "xBairro" , Left(::cXBairroe, 60))                                                           // Bairro do Emitente
                 ::cXml+= ::XmlTag( "cMun"    , Left(::SoNumero(::cMunfg), 7))                                                   // Código IBGE do emitente
                 ::cXml+= ::XmlTag( "xMun"    , Left(::cXmune, 60))                                                              // Cidade do Emitente
      	         ::cXml+= ::XmlTag( "UF"      , Left(::cUfe, 2))                                                                 // UF do Emitente
     	         ::cXml+= ::XmlTag( "CEP"     , Left(::SoNumero(::cCepe), 8))                                                    // CEP do Emitente
    	         ::cXml+= ::XmlTag( "cPais"   , Left(::cPais, 4))                                                                // Código do País emitente
    	         ::cXml+= ::XmlTag( "xPais"   , Left(::cXpaise, 60))                                                             // País Emitente da NF

                 If !Empty(::SoNumero(::cFonee))
	            ::cXml+= ::XmlTag( "fone" , Left(::SoNumero(::cFonee), 14))                                               // Telefone do Emitente
                 EndIf 
          ::cXml+= "</enderEmit>"
          
          ::cXml+= ::XmlTag( "IE" , Left(::SoNumero(::cIee), 14))                                                                // Inscrição Estadual do Emitente

          If !Empty(::cIme)                                                                                                      // não obrigatório
             ::cXml+= ::XmlTag( "IM" , Left(::SoNumero(::cIme), 15))                                                             // Inscrição Municipal do Emitente
          EndIf 

          If !Empty(::cCnaee)                                                                                                    // não obrigatório
             ::cXml+= ::XmlTag( "CNAE" , Left(::SoNumero(::cCnaee), 7))                                                          // CNAE do Emitente
          EndIf 

          ::cXml+= ::XmlTag( "CRT" , Iif(Val(::cCrt) <= 1 .or. !(::cCrt $ [1_2_3_4]), [1], ::cCrt))                              // Códigos de Detalhamento do Regime e da Situação TABELA A - Código de Regime Tributário(CRT)
                                                                                                                                 // 1 - Simples Nacional
                                                                                                                                 // 2 - Simples Nacional - excesso de sublimite da receita bruta
                                                                                                                                 // 3 - Regime Normal NOTAS EXPLICATIVAS
   ::cXml+= "</emit>"                                                                                                            // 4 - Mei
Return (Nil)

* -----------------> Metodo para gerar a tag do destinatário <---------------- *
METHOD fCria_Destinatario()
   Local lGerarDest:= .F., lGerarEnder:= .F.

   // Decidir se deve gerar <dest>
   lGerarDest:= (::cModelo == [55]) .or. (::cModelo == [65] .and. (!Empty(::cXnomed) .or. !Empty(::cCnpjd)))

   If lGerarDest
      ::cXml += "<dest>"

      // CNPJ/CPF
      If !Empty(::cCnpjd)
         If Len(::SoNumeroCnpj(::cCnpjd)) < 14                                                                                   // Pessoa Física - CPF
            ::cXml+= ::XmlTag("CPF", Left(::SoNumeroCnpj(::cCnpjd), 11))
         Else                                                                                                                    // Pessoa Jurídica - CNPJ
            ::cXml+= ::XmlTag("CNPJ", Left(::SoNumeroCnpj(::cCnpjd), 14))
         EndIf
      EndIf

      // Id estrangeiro
      If !Empty(::cIdestrangeiro) .and. ::cUfd == [EX]
         ::cXml+= ::XmlTag("idEstrangeiro", Left(::cIdestrangeiro, 20))
      EndIf

      // Nome
      If ::cAmbiente == [2]                                                                                                      // Homologação
         ::cXml+= ::XmlTag("xNome", "NF-E EMITIDA EM AMBIENTE DE HOMOLOGACAO - SEM VALOR FISCAL")
      Elseif !Empty(::cXnomed)                                                                                                   // Produção: só se tiver nome
         ::cXml+= ::XmlTag("xNome", Left(::cXnomed, 60))
      EndIf

      // a partir de 03/08/2026 obrigatório para ::cIndpres # 1
      // enderDest: gerar apenas se modelo 55 e houver dados de endereço
      lGerarEnder:= ::cModelo == [55] .and. (!Empty(::cXlgrd) .or. !Empty(::cNrod) .or. !Empty(::cXBairrod) .or. !Empty(::cCmund) .or. !Empty(::cXmund))

      If lGerarEnder
         ::cXml+= "<enderDest>"
         ::cXml+= ::XmlTag("xLgr", Left(::cXlgrd, 60))
         ::cXml+= ::XmlTag("nro", Left(::cNrod, 60))

         If !Empty(::cXcpld)
            ::cXml+= ::XmlTag("xCpl", Left(::cXcpld, 60))
         EndIf

         ::cXml+= ::XmlTag("xBairro", Left(::cXBairrod, 60))

         If ::cUfd == "EX"
            ::cXml+= ::XmlTag("cMun", "9999999")
            ::cXml+= ::XmlTag("xMun", "EXTERIOR")
            ::cXml+= ::XmlTag("UF"  , ::cUfd)
         Else
            ::cXml+= ::XmlTag("cMun", Left(::cCmund, 7))
            ::cXml+= ::XmlTag("xMun", Left(::cXmund, 60))
            ::cXml+= ::XmlTag("UF"  , Left(::cUfd, 2))
            ::cXml+= ::XmlTag("CEP" , Left(::SoNumero(::cCepd), 8))
         EndIf

         IF !Empty(::cPaisd)
            ::cXml+= ::XmlTag("cPais", Left(::cPaisd, 4))
         EndIf

         If !Empty(::cXpaisd)
            ::cXml+= ::XmlTag("xPais", Left(::cXpaisd, 60))
         EndIf

         If !Empty(::SoNumero(::cFoned))
            ::cXml+= ::XmlTag("fone", Left(::SoNumero(::cFoned), 14))
         EndIf

         ::cXml+= "</enderDest>"
      EndIf

      // indIEDest
      ::cXml+= ::XmlTag("indIEDest", If(::cModelo == [65] .or. ::cUfd == [EX], [9], Left(::cIndiedest, 1)))

      // IE só se modelo 55 e não exterior
      If !Empty(::cIed) .and. !(::cUfd == [EX]) .and. !(::cModelo == [65]) .and. ::cIndiedest == [1]
         ::cXml+= ::XmlTag("IE", Left(::SoNumero(::cIed), 14))
      EndIf

      // Email (opcional em ambos os modelos)
      If !Empty(::cEmaild)
         ::cXml+= ::XmlTag("email", Left(::cEmaild, 60))
      EndIf

      ::cXml+= "</dest>"
   EndIf
Return (Nil)

* ----------> Metodo para gerar a tag do // Contador Responsável <------------ *
METHOD fCria_Autxml()   // Marcelo Brigatti
   If !Empty(::cAutxml)
      ::cXml+= '<autXML>'
         If Len(::SoNumeroCnpj(::cAutxml)) < 14
            ::cXml+= ::XmlTag( "CPF"  , Left(::SoNumero(::cAutxml), 11))
         Else
            ::cXml+= ::XmlTag( "CNPJ" , Left(::SoNumeroCnpj(::cAutxml), 14))
         EndIf 
      ::cXml+= '</autXML>'
   EndIf 
Return (Nil)

* ----------> Metodo genérico Endereco <-------------------------------------- *
METHOD fCria_Endereco(cTipo)
   Local lCond, cCnpj, cXNome, cXFant, cXlgr, cNro, cXcpl, cXBairro, cMun, cXMun, cUf, cCep, cPais, cXPais, cFone, cEmail, cIE

   Do Case
      Case Lower(cTipo) == [retirada]
           lCond   := (Alltrim(::cXlgrd) # Alltrim(::cXlgrr))
           cCnpj   := ::cCnpjr
           cXNome  := ::cXnomer
           cXFant  := ::cXfantr
           cXlgr   := ::cXlgrr
           cNro    := ::cNror
           cXcpl   := ::cXcplr
           cXBairro:= ::cXBairror
           cMun    := ::cCmunr
           cXMun   := ::cXmunr
           cUf     := ::cUfr
           cCep    := ::cCepr
           cPais   := ::cPaisr
           cXPais  := ::cXpaisr
           cFone   := ::cFoner
           cEmail  := ::cEmailr
           cIE     := ::cIer
      Case Lower(cTipo) == [entrega]
           lCond   := (Alltrim(::cXlgrd) # Alltrim(::cXlgrg))
           cCnpj   := ::cCnpjg
           cXNome  := ::cXnomeg
           cXFant  := ::cXfantg
           cXlgr   := ::cXlgrg
           cNro    := ::cNrog
           cXcpl   := ::cXcplg
           cXBairro:= ::cXBairrog
           cMun    := ::cCmung
           cXMun   := ::cXmung
           cUf     := ::cUfg
           cCep    := ::cCepg
           cPais   := ::cPaisg
           cXPais  := ::cXpaisg
           cFone   := ::cFoneg
           cEmail  := ::cEmailg
           cIE     := ::cIeg
      Endcase

      If lCond
         ::cXml+= "<" + cTipo + ">"

         If Len(cCnpj) < 14
            ::cXml+= ::XmlTag("CPF"  , Left(cCnpj, 11))
         Else
            ::cXml+= ::XmlTag("CNPJ" , Left(cCnpj, 14))
         EndIf

         ::cXml+= ::XmlTag("xNome"   , Left(cXNome, 60))

         If !Empty(cXFant)
            ::cXml+= ::XmlTag("xFant", Left(cXFant, 60))
         EndIf

         ::cXml+= ::XmlTag("xLgr"    , Left(cXlgr, 60))
         ::cXml+= ::XmlTag("nro"     , Left(cNro, 60))

         If !Empty(cXcpl)
            ::cXml+= ::XmlTag("xCpl" , Left(cXcpl, 60))
         EndIf

         ::cXml+= ::XmlTag("xBairro" , Left(cXBairro, 60))
         ::cXml+= ::XmlTag("cMun"    , Left(cMun, 7))
         ::cXml+= ::XmlTag("xMun"    , Left(cXMun, 60))
         ::cXml+= ::XmlTag("UF"      , Left(cUf, 2))
         ::cXml+= ::XmlTag("CEP"     , Left(cCep, 8))
         ::cXml+= ::XmlTag("cPais"   , Left(cPais, 4))
         ::cXml+= ::XmlTag("xPais"   , Left(cXPais, 60))

         If !Empty(cFone)
            ::cXml+= ::XmlTag("fone" , Left(cFone, 14))
         EndIf

         If !Empty(cEmail)
            ::cXml+= ::XmlTag("email", Left(cEmail, 60))
         EndIf

         ::cXml+= ::XmlTag("IE"      , Left(cIE, 14))
         ::cXml+= "</" + cTipo + ">"
   EndIf
Return (Nil)

* ----------> Metodo para gerar a tag do endereço de retirada <--------------- *
METHOD fCria_Retirada()
Return(::fCria_Endereco([retirada]))

* ----------> Metodo para gerar a tag do endereço de entrega <---------------- *
METHOD fCria_Entrega()
Return(::fCria_Endereco([entrega]))
   
* ---------------> Metodo para gerar a tag dos itens da NFE <----------------- *
METHOD fCria_Produto()
   ::cXml+= [<det nItem="] + Left(NumberXml( ::nItem, 0 ), 3) + [">]
          ::cXml+= "<prod>"
                 ::cXml    += ::XmlTag( "cProd" , Left(::cProd, 60))

                 If !Empty(::cEan)
                    ::cXml += ::XmlTag( "cEAN"  , Left(::cEan, 14))
                 Else
                    ::cXml += ::XmlTag( "cEAN"  , [SEM GTIN])
                 EndIf 

                 If ::cAmbiente == [2] .and. ::cModelo == [65] .and. ::nItem == 1
                    ::cXml += ::XmlTag( "xProd" , [NOTA FISCAL EMITIDA EM AMBIENTE DE HOMOLOGACAO - SEM VALOR FISCAL])
                 Else
                    ::cXml += ::XmlTag( "xProd" , Left(::cXprod, 120))
                 EndIf 

                 ::cXml    += ::XmlTag( "NCM"      , Iif(Empty(::cNcm), [00], Left(::cNcm, 8)))                                  // Obrigatória informação do NCM completo (8 dígitos). Nota: Em caso de item de serviço ou item que não tenham produto (ex. transferência de crédito, crédito do ativo imobilizado, etc.), informar o valor 00 (dois zeros). (NT 2014/004)

                 If Len(::cNcm) > 8
        	    ::cXml += ::XmlTag( "EXTIPI" , [0] + Right(::cNcm, 2))                                                       // Excessão de IPI 
                 EndIf    

                 If !Empty(::cCest)
                    ::cXml += ::XmlTag( "CEST"  , Left(::SoNumero(::cCest), 7))
                 EndIf 

                 If !Empty(::cBenef)
                    If ::cBenef == [SEM CBENEF]
                       ::cXml += ::XmlTag( "cBenef"  , Left( ::cBenef, 10 ))
                    Else 
                       ::cXml += ::XmlTag( "cBenef"  , Left( ::cBenef, 2 )  + ::SoNumero( Right( ::cBenef, 8 ) ) )
                    EndIf
                 EndIf

                 ::cXml    += ::XmlTag( "CFOP"  , Left(::SoNumero(::cCfOp), 4))
                 ::cXml    += ::XmlTag( "uCom"  , Left(::cUcom, 6))
                 ::cXml    += ::XmlTag( "qCom"  , ::nQcom, 4)
                 ::cXml    += ::XmlTag( "vUnCom", ::nVuncom, 5)
                 ::cXml    += ::XmlTag( "vProd" , ::nVprod:= Round(::nQcom * ::nVuncom, 2))
                 ::nVprod_t+= ::nVprod                                                                                           // já acumula o valor dos produtos para os totais

                 // --- NOVO: NT 2026.008 - Valor Líquido do Produto ---
                 // NT 2026.008: campos opcionais; emitir ambos se houver valor informado.
                 If ::vUnComLiq # 0 .or. ::vProdLiq # 0
                    ::cXml += ::XmlTag( "vUnComLiq", ::vUnComLiq, 10 )
                    If ::vProdLiq == 0 .and. ::nQcom # 0
                       ::vProdLiq := Round( ::vUnComLiq * ::nQcom, 2 )
                    EndIf
                    ::cXml += ::XmlTag( "vProdLiq", ::vProdLiq, 2 )
                    ::vProdLiqTot_t += ::vProdLiq
                 EndIf 
                 // ----------------------------------------------------

                 If !Empty(::cEantrib)
                    ::cXml+= ::XmlTag( "cEANTrib" , Left(::cEantrib, 14))
                 Else
                    ::cXml+= ::XmlTag( "cEANTrib" , [SEM GTIN])
                 EndIf 

                 ::cXml+= ::XmlTag( "uTrib"    , Left(::cUcom, 6))
                 ::cXml+= ::XmlTag( "qTrib"    , ::nQcom, 4)
                 ::cXml+= ::XmlTag( "vUnTrib"  , ::nVuncom, 5)

                 If !Empty(::nVfrete)
                    ::cXml += ::XmlTag( "vFrete", ::nVfrete)
                 EndIf 
                 ::nVFrete_t+= ::nVfrete                                                                                         // já acumula o valor dos fretes para os totais

                 If !Empty(::nVseg)
                    ::cXml+= ::XmlTag( "vSeg"  , ::nVseg)
                 EndIf 
                 ::nVseg_t+= ::nVseg                                                                                             // já acumula o valor dos seguros para os totais

                 If !Empty(::nVdesc)
                    ::cXml += ::XmlTag( "vDesc" , ::nVdesc)
                 EndIf 
                 ::nVDesc_t+= ::nVdesc                                                                                           // já acumula o valor dos descontos para os totais

                 If !Empty(::nVoutro)
                    ::cXml  += ::XmlTag( "vOutro" , ::nVoutro)
                 EndIf 
                 ::nVOutro_t+= ::nVoutro                                                                                         // já acumula o valor dos descontos para os totais
 
                 ::cXml+= ::XmlTag( "indTot", Iif(!(::cIndtot $ [0_1]), [0], Left(::cIndtot, 1)))                                // Indica se valor do Item (vProd) entra no valor total da NF-e (vProd). 0=Valor do item (vProd) não compõe o valor total da NF-e 1=Valor do item (vProd) compõe o valor total da NF-e (vProd) (v2.0)

                 If !Empty(::cXped)                                                                                              // Marcelo Brigatti 
                    ::cXml+= ::XmlTag( "xPed"      , Left(::cXped, 15))                                                          // número do pedido de compra
                    ::cXml+= ::XmlTag( "nItemPed"  , ::nNitemped, 0)                                                             // número do ítem do pedido de compra 
                 EndIf   

                 If !Empty(::cNfci)                
                    ::cXml+= ::XmlTag( "nFCI"      , Left(::cNfci, 36))                                                          // Informação relacionada com a Resolução 13/2012 do Senado Federal. Formato: Algarismos, letras maiúsculas de "A" a "F" e o caractere hífen. Exemplo: B01F70AF-10BF-4B1F-848C-65FF57F616FE
                 EndIf   

                 ::fCria_ProdCombustivel()                                                                                       // somente 1 vez correto aqui 1-1
                 ::fCria_ProdVeiculo()                                                                                           // somente 1 vez correto aqui 1-1
                 ::fCria_ProdMedicamento()                                                                                       // somente 1 vez correto aqui 1-1

                 // está errado aqui feito somente para testar xml ou se tiver um só produto de importação
                 If Len(AllTrim(::cNdi)) > 0
                    ::fCria_ProdImporta()
                 EndIf 

          ::cXml+= "</prod>"
           
          ::cXml+= "<imposto>"                                                                                                   // BLOCO M - IMPOSTOS
                 If ::nVtottrib > 0 .and. SubStr(::cCfOp, 2, 3) # [010]                                                          // lei transparência
                    ::cXml      += ::XmlTag("vTotTrib", ::nVtottrib)
                    ::nVtottribt+= ::nVtottrib                                                                                   // já acumula o valor dos tributos para os totais
                 EndIf 

                 ::fCria_ProdutoIcms()
                 ::fCria_ProdutoIpi() 
                 ::fCria_ProdutoII()
                 ::fCria_ProdutoPisCofins()
                 ::fCria_ProdutoIs()
                 ::fCria_ProdutoIbscbs()
          ::cXml+= "</imposto>"

          If !Empty(::cInfadprod)
             ::cXml+= ::XmlTag( "infAdProd", Left( ::cInfadprod, 500))
          Else
             If ::lVtottrib == .T. .and. ::nVtottrib # 0                                                                         // lei transparência informações adicionais do produtos
                ::cXml+= ::XmlTag( "infAdProd", Left(Iif(::nVtottrib > 0, [Valor aproximado dos tributos federais, estaduais e municipais: R$ ] + NumberXml(::nVtottrib, 2) + [ Fonte IBPT. ], []) + ::cInfadprod , 500))
             EndIf 
          EndIf                   

          If !Empty(::nVitemRtc)
             ::cXml+= ::XmlTag( "vItem", ::nVitemRtc)
             ::nVitemRtc_t+= ::nVitemRtc
          EndIf

          If !Empty(::cDfeRefChave)
             ::cXml+= "<DFeReferenciado>"
                    ::cXml+= ::XmlTag( "chaveAcesso", Left(::SoNumeroCnpj(::cDfeRefChave), 44))
                    If ::nDfeRefItem > 0
                       ::cXml+= ::XmlTag( "nItem", ::nDfeRefItem, 0)
                    EndIf
             ::cXml+= "</DFeReferenciado>"
          EndIf
   ::cXml+= "</det>"
Return (Nil)

* ----------------> Metodo para gerar a tag de veicProd <----------------- *
METHOD fCria_ProdVeiculo()  // Grupo JA. Detalhamento Específico de Veículos novos                                                                               
   If !Empty(::cChassi)
      ::cXml+= "<veicProd>"
             ::cXml+= ::XmlTag( "tpOp"         , Iif(!(::cTpOp $ [0_1_2_3]), [0], Left(::cTpOp, 1)))                                                              // 1=Venda concessionária, 2=Faturamento direto para consumidor final 3=Venda direta para grandes consumidores (frotista, governo, ...) 0=Outros
             ::cXml+= ::XmlTag( "chassi"       , Left(::SoNumero(::cChassi), 17))                                                                                 // Chassi do veículo - VIN (código-identificação-veículo)
             ::cXml+= ::XmlTag( "cCor"         , Left(::cCor, 4))                                                                                                 // Cor - Código de cada montadora
             ::cXml+= ::XmlTag( "xCor"         , Left(::cXcor, 40))                                                                                               // Descrição da Cor 
             ::cXml+= ::XmlTag( "pot"          , Left(::cPot, 4))                                                                                                 // Potência Motor (CV)             
             ::cXml+= ::XmlTag( "cilin"        , Left(::cCilin, 9))                                                                                               // Potência máxima do motor do veículo em cavalo vapor (CV). (potência-veículo)
             ::cXml+= ::XmlTag( "pesoL"        , ::nPesolvei, 4)                                                                                                  // Em toneladas - 4 casas decimais                                                     
             ::cXml+= ::XmlTag( "pesoB"        , ::nPesobvei, 4)                                                                                                  // Peso Bruto Total - em tonelada - 4 casas decimais
             ::cXml+= ::XmlTag( "nSerie"       , Left(::cNserie, 9))                                                                                              // Serial (série)
             ::cXml+= ::XmlTag( "tpComb"       , Iif(!(::cTpcomb $ [01_02_03_04_05_06_07_08_09_10_11_12_13_14_15_16_17_18]), [01], Left(::cTpcomb, 2)))           // Utilizar Tabela RENAVAM (v2.0) 01 - álcool, 02 - Gasolina, 03 - Diesel, 04 - Gasogênio, 05 - Gás Metano, 06 - Elétrico/Fonte Interna, 07 - Elétrico/Fonte Externa, 08 - Gasolina/Gás Natural Combustível, 09 - álcool/Gás Natural Combustível, 10 - Diesel/Gás Natural Combustível, 11 - Vide/Campo/Observação, 12 - álcool/Gás Natural Veicular, 13 - Gasolina/Gás Natural Veicular, 14 - Diesel/Gás Natural Veicular, 15 - Gás Natural Veicular, 16 - álcool/Gasolina, 17 - Gasolina/álcool/Gás Natural Veicular, 18 - Gasolina/elétrico                                                    
             ::cXml+= ::XmlTag( "nMotor"       , Left(::cNmotor, 21))                                                                                             // Número de Motor
             ::cXml+= ::XmlTag( "CMT"          , ::nCmt, 4)                                                                                                       // CMT - Capacidade Máxima de Tração - em Toneladas 4 casas decimais (v2.0)
             ::cXml+= ::XmlTag( "dist"         , Left(::cDist, 4))                                                                                                // Distância entre eixos
             ::cXml+= ::XmlTag( "anoMod"       , Left(::cAnomod, 4))                                                                                              // Ano Modelo de Fabricação
             ::cXml+= ::XmlTag( "anoFab"       , Left(::cAnofab, 4))                                                                                              // Ano de Fabricação
             ::cXml+= ::XmlTag( "tpVeic"       , Iif(!(::cTpveic $ [02_03_04_05_06_07_08_10_11_13_14_17_18_19_20_21_22_23_24_25_26]), [02], Left(::cTpveic, 2)))  // Utilizar Tabela RENAVAM, conforme exemplos abaixo: 02=CICLOMOTO; 03=MOTONETA; 04=MOTOCICLO; 05=TRICICLO; 06=AUTOMÓVEL; 07=MICRO-ÔNIBUS; 08=ÔNIBUS; 10=REBOQUE; 11=SEMIRREBOQUE; 13=CAMIONETA; 14=CAMINHÃO; 17=CAMINHÃO TRATOR; 18=TRATOR RODAS; 19=TRATOR ESTEIRAS; 20=TRATOR MISTO; 21=QUADRICICLO; 22=ESP / ÔNIBUS; 23=CAMINHONETE; 24=CARGA/CAM; 25=UTILITÁRIO; 26=MOTOR-CASA
             ::cXml+= ::XmlTag( "espVeic"      , Iif(!(::cEspveic $ [1_2_3_4_5_6]), [1], Left(::cEspveic, 1)))                                                    // Utilizar Tabela RENAVAM 1=PASSAGEIRO; 2=CARGA; 3=MISTO;4=CORRIDA; 5=TRAÇÃO; 6=ESPECIAL;
             ::cXml+= ::XmlTag( "VIN"          , Iif(!(::cVin $ [N_R]), [N], Left(::cVin, 1)))                                                                    // Condição do VIN Informa-se o veículo tem VIN (chassi) remarcado. R=Remarcado; N=Normal
             ::cXml+= ::XmlTag( "condVeic"     , Iif(!(::cCondveic $ [1_2_3]), [1], Left(::cCondveic, 1)))                                                        // Condição do Veículo 1=Acabado; 2=Inacabado; 3=Semiacabado
             ::cXml+= ::XmlTag( "cMod"         , Left(::cCmod, 6))                                                                                                // Código Marca Modelo                                                  
             ::cXml+= ::XmlTag( "cCorDENATRAN" , Iif(!(::cCordenatran $ [01_02_03_04_05_06_07_08_09_10_11_13_14_15_16]), [01], Left(::cCorDENATRAN, 2)))          // Segundo   AS regras de pré-cadastro do DENATRAN (v2.0) 01=AMARELO, 02=AZUL, 03=BEGE,04=BRANCA, 05=CINZA, 06=-DOURADA,07=GRENÁ, 08=LARANJA, 09=MARROM,10=PRATA, 11=PRETA, 12=ROSA, 13=ROXA,14=VERDE, 15=VERMELHA, 16=FANTASIA
             ::cXml+= ::XmlTag( "lota"         , Left(::cLota, 3))                                                                                                // Quantidade máxima permitida de passageiros sentados, inclusive o motorista. (v2.0)
             ::cXml+= ::XmlTag( "tpRest"       , Iif(!(::cTprest $ [0_1_2_3_4_9]), [0], Left(::cTprest, 1)))                                                      // Restrição 0=não há; 1=Alienação Fiduciária; 2=Arrendamento Mercantil; 3=Reserva de Domínio; 4=Penhor de Veículos; 9=Outras. (v2.0)
      ::cXml+= "</veicProd>"
   EndIf 
Return (Nil)

* ----------------> Metodo para gerar a Tag arma <---------------------------- *
METHOD fCria_ProdArmamento()  // Tag arma - Grupo L. Detalhamento Específico de Armamentos
   Local cTexto:= [], cTexto1:= [], nPosIni, nPosFim

   If !Empty(::cNserie_a)
      If [<det nItem="] + Left(NumberXml(::nItem, 0 ), 3) + [">] $ ::cXml
         cTexto:= fRemoveDet(::cXml, ::nItem)

         cTexto1+= "<arma>"
                cTexto1+= ::XmlTag( "tpArma" , Iif(!(::cTparma $ [0_1]), [0], Left(::cTparma, 1)))                               // Indicador do tipo de arma de fogo 0=Uso permitido; 1=Uso restrito
                cTexto1+= ::XmlTag( "nSerie" , Left(::cNserie_a, 15))                                                            // Número de série da arma
                cTexto1+= ::XmlTag( "nCano"  , Left(::cNcano, 15))                                                               // Número de série do cano
                cTexto1+= ::XmlTag( "descr"  , Left(::cDescr_a, 256))                                           // Descrição completa da arma, compreendendo: calibre, marca, capacidade, tipo de funcionamento, comprimento e demais elementos que permitam a sua perfeita identificação.
         cTexto1+= "</arma>"

         cTexto := StrTran(cTexto, "</prod>", cTexto1 + "</prod>")
         nPosIni:= Hb_At([<det nItem="] + Left(NumberXml(::nItem, 0 ), 3) + [">] , ::cXml)
         nPosFim:= Hb_At("</det>", ::cXml, nPosIni) + 6
         ::cXml := Substr(::cXml, 1, nPosIni - 1) + cTexto + Substr(::cXml, nPosFim)
      EndIf 
   EndIf 

   Release cTexto, cTexto1, nPosIni, nPosFim
Return (Nil)

* ---------------------> Função para remover tag de Detalhe <------------------ *
Static Function fRemoveDet(cTxtXml, nItem)
   Local nPosIni, nPosFim

   nPosIni := Hb_At([<det nItem="] + Left(NumberXml(nItem, 0 ), 3) + [">] , cTxtXml)
   nPosFim := Hb_At("</indTot>", cTxtXml, nPosIni) + 9
   cTxtXml := Substr(cTxtXml, nPosIni, nPosFim)

   Release nPosIni, nPosFim
Return (cTxtXml)

* ----------------> Metodo para gerar a tag de Detalhe Medicam. <------------- *
METHOD fCria_ProdMedicamento() // Grupo K. Detalhamento Específico de Medicamento e de matérias-primas farmacêuticas
   If !Empty(::nVpmc)
      ::cXml+= "<med>"
             ::cXml+= ::XmlTag( "cProdANVISA"       , Left(::cProdanvisa, 13))                                                   // Código de Produto da ANVISA - Utilizar o número do registro ANVISA ou preencher com o literal “ISENTO”, no caso de medicamento isento de registro na ANVISA. (Incluído na NT2016.002. Atualizado na NT 2018.005)

             If !Empty(::cXmotivoisencao)
                ::cXml+= ::XmlTag( "xMotivoIsencao" , Left(::cXmotivoisencao, 255))                                              // Motivo da isenção da ANVISA - Obs.: Para medicamento isento de registro na ANVISA, informar o número da decisão que o isenta, como por exemplo o número da Resolução da Diretoria Colegiada da ANVISA (RDC). (Criado na NT 2018.005) 
             EndIf 

             ::cXml+= ::XmlTag( "vPMC"              , ::nVpmc)                                                                   // Preço máximo consumidor
      ::cXml+= "</med>"
   EndIf 
Return (Nil)

* ----------------> Metodo para gerar a tag de combustíveis <----------------- *
METHOD fCria_ProdCombustivel()                                                                                                   // Marcelo de Paula, Marcelo Brigatti

   // Número ANP para combustíveis
   If ::cCfOp $ [1662_2662_5651_5652_5653_5654_5655_5656_5657_5658_5659_5660_5661_5662_5663_5664_5665_5666_5667_6651_6652_6653_6654_6655_6656_6657_6658_6659_6660_6661_6662_6663_6664_6665_6666_6667_7651_7654_7667]
      ::cXml+= "<comb>"
             ::cXml+= ::XmlTag( "cProdANP" , Left(::SoNumero(::cCprodanp), 9))                                                   // Código de produto da ANP
             ::cXml+= ::XmlTag( "descANP"  , Left(::cDescanp, 95))                                                               // Descrição do produto conforme ANP
             If ::nQtemp > 0
                ::cXml+= ::XmlTag( "qTemp" , ::nQtemp, 4)                                                                        // Quantidade de combustível faturada à temperatura ambiente.
             EndIf   
             ::cXml+= ::XmlTag( "UFCons"   , Left(::cUfd, 2))

             If ::nQbcprod  > 0
                ::cXml+= "<CIDE>"
                       ::cXml+= ::XmlTag( "qBCProd"    , ::nQbcprod, 4)                                                          // Informar a BC da CIDE em quantidade
                       ::cXml+= ::XmlTag( "vAliqProd"  , ::nValiqprod, 4)                                                        // Informar o valor da alíquota em reais da CIDE
                       ::cXml+= ::XmlTag( "vCIDE"      , ::nVcide)                                                               // Informar o valor da CIDE
                ::cXml+= "</CIDE>"
             EndIf 
      ::cXml+= "</comb>"
   EndIf 
Return (Nil)

* --------------------> Metodo para gerar a tag do ICMS <--------------------- *
METHOD fCria_ProdutoIcms()
   If ::cCsticms  $ [000_002_010_015_020_030_040_041_050_051_060_070_071_090_101_102_103_201_202_203_300_400_500_900]
      ::cXml+= "<ICMS>"                                                                                                          // BLOCO N - ICMS NORMAL E ST
             Do Case
                Case ::cCsticms == [000]
                     ::cXml+= "<ICMS00>"
                            ::cXml    += ::XmlTag( "orig"  , Iif(!(::cOrig $ [0_1_2_3_4_5_6_7_8]), [0], Left(::cOrig, 1)))
                            ::cXml    += ::XmlTag( "CST"   , SubStr(::cCsticms, 2, 2))
                            ::cXml    += ::XmlTag( "modBC" , Iif(!(::cModbc $ [0_1_2_3]), [0], Left(::cModbc, 1)))               // Modalidade de determinação da BC do ICMS. 0=Margem Valor Agregado (%); 1=Pauta (Valor);2=Preço Tabelado Máx. (valor); 3=Valor da operação.
                            ::cXml    += ::XmlTag( "vBC"   , ::nVbc)
                            ::cXml    += ::XmlTag( "pICMS" , ::nPicms, 4)
                            ::cXml    += ::XmlTag( "vICMS" , Iif( ::nVicms # 0, ::nVicms, ::nVicms:= Round(::nVbc * (::nPicms / 100), 2) ) )
                            ::nVbc_t  += ::nVbc                                                                                  // já acumula o valor da base de cálculo para os totais
                            ::nVicms_t+= ::nVicms                                                                                // já acumula o valor do icms para os totais
                     ::cXml+= "</ICMS00>"
                Case ::cCsticms == [010]
                     ::cXml+= "<ICMS10>"
                            ::cXml    += ::XmlTag( "orig"    , Iif(!(::cOrig $ [0_1_2_3_4_5_6_7_8]), [0], Left(::cOrig, 1)))
                            ::cXml    += ::XmlTag( "CST"     , SubStr(::cCsticms, 2, 2))
                            ::cXml    += ::XmlTag( "modBC"   , Iif(!(::cModbc $ [0_1_2_3]), [0], Left(::cModbc, 1)))             // Modalidade de determinação da BC do ICMS. 0=Margem Valor Agregado (%); 1=Pauta (Valor);2=Preço Tabelado Máx. (valor); 3=Valor da operação.
                            ::cXml    += ::XmlTag( "vBC"     , ::nVbc)
                            ::cXml    += ::XmlTag( "pICMS"   , ::nPicms, 4)
                            ::cXml    += ::XmlTag( "vICMS"   , Iif( ::nVicms # 0, ::nVicms, ::nVicms:= Round(::nVbc * (::nPicms / 100), 2) ) )
                            ::cXml    += ::XmlTag( "modBCST" , Iif(!(::cModbcst $ [0_1_2_3_4_5_6]), [3], Left(::cModbcst, 1)))   // Modalidade de determinação da BC do ICMS ST. 0=Preço tabelado ou máximo sugerido, 1=Lista Negativa (valor), 2=Lista Positiva (valor);3=Lista Neutra (valor), 4=Margem Valor Agregado (%), 5=Pauta (valor), 6 = Valor da operação (NT 2019.001)
                            ::cXml    += ::XmlTag( "pMVAST"  , ::nPmvast, 4)
                            ::cXml    += ::XmlTag( "vBCST"   , ::nVbcst)
                            ::cXml    += ::XmlTag( "pICMSST" , ::nPicmst, 4)
                            ::cXml    += ::XmlTag( "vICMSST" , ::nVicmsst:= Round(::nVbcst * (::nPicmst / 100), 2) )
                            ::nVbc_t  += ::nVbc                                                                                  // já acumula o valor da base de cálculo para os totais
                            ::nVbcst_t+= ::nVbcst                                                                                // já acumula o valor dos base de cálculo da subs. tributária para os totais
                            ::nVicms_t+= ::nVicms                                                                                // já acumula o valor do icms para os totais
                     ::cXml+= "</ICMS10>"
                Case ::cCsticms == [020]
                     ::cXml+= "<ICMS20>"
                            ::cXml    += ::XmlTag( "orig"   , Iif(!(::cOrig $ [0_1_2_3_4_5_6_7_8]), [0], Left(::cOrig, 1)))
                            ::cXml    += ::XmlTag( "CST"    , SubStr(::cCsticms, 2, 2))
                            ::cXml    += ::XmlTag( "modBC"  , Iif(!(::cModbc $ [0_1_2_3]), [0], Left(::cModbc, 1)))              // Modalidade de determinação da BC do ICMS. 0=Margem Valor Agregado (%); 1=Pauta (Valor);2=Preço Tabelado Máx. (valor); 3=Valor da operação.
                            ::cXml    += ::XmlTag( "pRedBC" , ::nPredbc, 4)
                            ::cXml    += ::XmlTag( "vBC"    , ::nVbc)
                            ::cXml    += ::XmlTag( "pICMS"  , ::nPicms, 4)
                            ::cXml    += ::XmlTag( "vICMS"  , ::nVicms:= Round(::nVbc * (::nPicms / 100), 2) )
                         ::nVbc_t  += ::nVbc                                                                                     // já acumula o valor da base de cálculo para os totais
                         ::nVicms_t+= ::nVicms                                                                                   // já acumula o valor do icms para os totais
                     ::cXml+= "</ICMS20>"
                Case ::cCsticms == [030]
                     ::cXml+= "<ICMS30>"
                            ::cXml    += ::XmlTag( "orig"     , Iif(!(::cOrig $ [0_1_2_3_4_5_6_7_8]), [0], Left(::cOrig, 1)))
                            ::cXml    += ::XmlTag( "CST"      , SubStr(::cCsticms, 2, 2))
                            ::cXml    += ::XmlTag( "modBCST"  , Iif(!(::cModbcst $ [0_1_2_3_4_5_6]), [3], Left(::cModbcst, 1)))  // Modalidade de determinação da BC do ICMS ST. 0=Preço tabelado ou máximo sugerido, 1=Lista Negativa (valor), 2=Lista Positiva (valor);3=Lista Neutra (valor), 4=Margem Valor Agregado (%), 5=Pauta (valor), 6 = Valor da operação (NT 2019.001)
                            ::cXml    += ::XmlTag( "pMVAST"   , ::nPmvast, 4)
                            ::cXml    += ::XmlTag( "pRedBCST" , ::nPredbcst, 4)
                            ::cXml    += ::XmlTag( "vBCST"    , ::nVbcst)
                            ::cXml    += ::XmlTag( "pICMSST"  , ::nPicmst, 4)
                            ::cXml    += ::XmlTag( "vICMSST"  , ::nVicmsst:= Round(::nVbcst * (::nPicmst / 100), 2) )
                            ::nVbcst_t+= ::nVbcst                                                                                // já acumula o valor dos base de cálculo da subs. tributária para os totais
                     ::cXml+= "</ICMS30>"
                Case ::cCsticms $ [040_041_050]
                     ::cXml+= "<ICMS40>"
                            ::cXml    += ::XmlTag( "orig"  , Iif(!(::cOrig $ [0_1_2_3_4_5_6_7_8]), [0], Left(::cOrig, 1)))
                            ::cXml    += ::XmlTag( "CST"   , SubStr(::cCsticms, 2, 2))
                     ::cXml+= "</ICMS40>"
                Case ::cCsticms == [051]
                     ::cXml+= "<ICMS51>"
                            ::cXml    += ::XmlTag( "orig"  , Iif(!(::cOrig $ [0_1_2_3_4_5_6_7_8]), [0], Left(::cOrig, 1)))
                            ::cXml    += ::XmlTag( "CST"   , SubStr(::cCsticms, 2, 2))
                            ::cXml    += ::XmlTag( "modBC" , Iif(!(::cModbc $ [0_1_2_3]), [0], Left(::cModbc, 1)))               // Modalidade de determinação da BC do ICMS. 0=Margem Valor Agregado (%); 1=Pauta (Valor);2=Preço Tabelado Máx. (valor); 3=Valor da operação.
                     ::cXml+= "</ICMS51>"
                Case ::cCsticms == [060]
                     ::cXml+= "<ICMS60>"
                            ::cXml    += ::XmlTag( "orig"  , Iif(!(::cOrig $ [0_1_2_3_4_5_6_7_8]), [0], Left(::cOrig, 1)))
                            ::cXml    += ::XmlTag( "CST"   , SubStr(::cCsticms, 2, 2))
                            If ::nVbcstret # 0
                               ::cXml    += ::XmlTag( "vBCSTRet"       , ::nVbcstret)
                               ::cXml    += ::XmlTag( "pST"            , ::nPst, 4)
                               ::cXml    += ::XmlTag( "vICMSSubstituto", ::nVicmssubstituto)
                               ::cXml    += ::XmlTag( "vICMSSTRet"     , ::nVicmstret)
                            EndIf
                     ::cXml+= "</ICMS60>"
                Case ::cCsticms == [070]
                     ::cXml+= "<ICMS70>"
                            ::cXml    += ::XmlTag( "orig"    , Iif(!(::cOrig $ [0_1_2_3_4_5_6_7_8]), [0], Left(::cOrig, 1)))
                            ::cXml    += ::XmlTag( "CST"     , SubStr(::cCsticms, 2, 2))
                            ::cXml    += ::XmlTag( "modBC"   , Iif(!(::cModbc $ [0_1_2_3]), [0], Left(::cModbc, 1)))             // Modalidade de determinação da BC do ICMS. 0=Margem Valor Agregado (%); 1=Pauta (Valor);2=Preço Tabelado Máx. (valor); 3=Valor da operação.
                            ::cXml    += ::XmlTag( "pRedBC"  , ::nPredbc, 4)
                            ::cXml    += ::XmlTag( "vBC"     , ::nVbc)
                            ::cXml    += ::XmlTag( "pICMS"   , ::nPicms, 4)
                            ::cXml    += ::XmlTag( "vICMS" , Iif( ::nVicms # 0, ::nVicms, ::nVicms:= Round(::nVbc * (::nPicms / 100), 2) ) )
                            ::cXml    += ::XmlTag( "modBCST" , Iif(!(::cModbcst $ [0_1_2_3_4_5]), [3], Left(::cModbcst, 1)))     // Modalidade de determinação da BC do ICMS ST. 0=Preço tabelado ou máximo sugerido, 1=Lista Negativa (valor), 2=Lista Positiva (valor);3=Lista Neutra (valor), 4=Margem Valor Agregado (%), 5=Pauta (valor) // Só até o 5 aqui
                            ::cXml    += ::XmlTag( "pMVAST"  , ::nPmvast, 4)
                            ::cXml    += ::XmlTag( "vBCST"   , ::nVbcst)
                            ::cXml    += ::XmlTag( "pICMSST" , ::nPicmst, 4)
                            ::cXml    += ::XmlTag( "vICMSST" , ::nVicmsst:= Round(::nVbcst * (::nPicmst / 100), 2) )
                            ::cXml    += ::XmlTag( "pBCOp"   , 1, 4)
                            ::cXml    += ::XmlTag( "UFST"    , Left(::cUfd, 2))
                            ::nVbc_t  += ::nVbc                                                                                  // já acumula o valor da base de cálculo para os totais
                            ::nVbcst_t+= ::nVbcst                                                                                // já acumula o valor dos base de cálculo da subs. tributária para os totais
                            ::nVicms_t+= ::nVicms                                                                                // já acumula o valor do icms para os totais
                     ::cXml+= "</ICMS70>"
                Case ::cCsticms == [090]
                     ::cXml+= "<ICMS90>"
                            ::cXml    += ::XmlTag( "orig"    , Iif(!(::cOrig $ [0_1_2_3_4_5_6_7_8]), [0], Left(::cOrig, 1)))
                            ::cXml    += ::XmlTag( "CST"     , SubStr(::cCsticms, 2, 2))
                            ::cXml    += ::XmlTag( "modBC"   , Iif(!(::cModbc $ [0_1_2_3]), [0], Left(::cModbc, 1)))             // Modalidade de determinação da BC do ICMS. 0=Margem Valor Agregado (%); 1=Pauta (Valor);2=Preço Tabelado Máx. (valor); 3=Valor da operação.
                            If !Empty(::nPredbc)
                               ::cXml += ::XmlTag( "pRedBC"  , ::nPredbc, 4)
                            EndIf
                            ::cXml    += ::XmlTag( "vBC"     , ::nVbc)
                            ::cXml    += ::XmlTag( "pICMS"   , ::nPicms, 4)
                            ::cXml    += ::XmlTag( "vICMS"   , Iif( ::nVicms # 0, ::nVicms, ::nVicms:= Round(::nVbc * (::nPicms / 100), 2) ) )
                            ::nVbc_t  += ::nVbc                                                                                  // já acumula o valor da base de cálculo para os totais
                            ::nVicms_t+= ::nVicms                                                                                // já acumula o valor do icms para os totais
                     ::cXml+= "</ICMS90>"
                // *** INFO-11: ICMS Monofasico (NT 2024.001) ***
                Case ::cCsticms == [002]           // ICMS02 - Tributacao monofasica propria
                     ::cXml+= "<ICMS02>"
                            ::cXml    += ::XmlTag( "orig"      , Iif(!(::cOrig $ [0_1_2_3_4_5_6_7_8]), [0], Left(::cOrig, 1)))
                            ::cXml    += ::XmlTag( "CST"       , SubStr(::cCsticms, 2, 2))
                            ::cXml    += ::XmlTag( "qBCMono"   , ::nQbcmono)
                            ::cXml    += ::XmlTag( "adRemICMS" , ::nAdremicms, 4)   // aliq. ad rem em R$/unid - TDec_1104
                            ::cXml    += ::XmlTag( "vICMSMono" , ::nVicmsmono:= Round(::nQbcmono * ::nAdremicms, 2))
                            ::nQbcmono_t   += ::nQbcmono
                            ::nVicmsmono_t += ::nVicmsmono
                     ::cXml+= "</ICMS02>"

                Case ::cCsticms == [015]           // ICMS15 - Monofasico proprio + responsabilidade de retencao
                     ::cXml+= "<ICMS15>"
                            ::cXml    += ::XmlTag( "orig"           , Iif(!(::cOrig $ [0_1_2_3_4_5_6_7_8]), [0], Left(::cOrig, 1)))
                            ::cXml    += ::XmlTag( "CST"            , SubStr(::cCsticms, 2, 2))
                            ::cXml    += ::XmlTag( "qBCMono"        , ::nQbcmono)
                            ::cXml    += ::XmlTag( "adRemICMS"      , ::nAdremicms, 4)      // TDec_1104
                            ::cXml    += ::XmlTag( "vICMSMono"      , ::nVicmsmono:= Round(::nQbcmono * ::nAdremicms, 2))
                            ::cXml    += ::XmlTag( "qBCMonoReten"   , ::nQbcmonoreten)
                            ::cXml    += ::XmlTag( "adRemICMSReten" , ::nAdremicmsreten, 4) // TDec_1104
                            ::cXml    += ::XmlTag( "vICMSMonoReten" , ::nVicmsmonoreten:= Round(::nQbcmonoreten * ::nAdremicmsreten, 2))
                            ::nQbcmono_t        += ::nQbcmono
                            ::nVicmsmono_t      += ::nVicmsmono
                            ::nQbcmonoreten_t   += ::nQbcmonoreten
                            ::nVicmsmonoreten_t += ::nVicmsmonoreten
                     ::cXml+= "</ICMS15>"

                Case ::cCsticms == [071]           // ICMS71 - Monofasico proprio com diferimento
                     ::cXml+= "<ICMS71>"
                            ::cXml    += ::XmlTag( "orig"      , Iif(!(::cOrig $ [0_1_2_3_4_5_6_7_8]), [0], Left(::cOrig, 1)))
                            ::cXml    += ::XmlTag( "CST"       , SubStr(::cCsticms, 2, 2))
                            ::cXml    += ::XmlTag( "qBCMono"   , ::nQbcmono)
                            ::cXml    += ::XmlTag( "adRemICMS" , ::nAdremicms, 4)   // TDec_1104
                            ::cXml    += ::XmlTag( "vICMSMono" , ::nVicmsmono:= Round(::nQbcmono * ::nAdremicms, 2))
                            ::nQbcmono_t   += ::nQbcmono
                            ::nVicmsmono_t += ::nVicmsmono
                     ::cXml+= "</ICMS71>"

                Case ::cCsticms == [101] .and. ::cCrt == [1]
                     ::cXml+= "<ICMSSN101>"
                            ::cXml    += ::XmlTag( "orig"        , Iif(!(::cOrig $ [0_1_2_3_4_5_6_7_8]), [0], Left(::cOrig, 1)))
                            ::cXml    += ::XmlTag( "CSOSN"       , Left(::cCsticms, 3))
                            ::cXml    += ::XmlTag( "pCredSN"     , ::nPcredsn, 4)
                            ::cXml    += ::XmlTag( "vCredICMSSN" , ::nVcredicmssn)
                     ::cXml+= "</ICMSSN101>"
                Case ::cCsticms $ [102_103_300_400] .and. (::cCrt == [1] .or. ::cCrt == [4])
                     ::cXml+= "<ICMSSN102>"
                            ::cXml    += ::XmlTag( "orig"  , Iif(!(::cOrig $ [0_1_2_3_4_5_6_7_8]), [0], Left(::cOrig, 1)))
                            ::cXml    += ::XmlTag( "CSOSN" , Left(::cCsticms, 3))
                     ::cXml+= "</ICMSSN102>"
                Case ::cCsticms == [201] .and. ::cCrt == [1]
                     ::cXml+= "<ICMSSN201>"
                            ::cXml    += ::XmlTag( "orig"     , Iif(!(::cOrig $ [0_1_2_3_4_5_6_7_8]), [0], Left(::cOrig, 1)))
                            ::cXml    += ::XmlTag( "CSOSN"    , Left(::cCsticms, 3))
                            ::cXml    += ::XmlTag( "modBCST"  , Iif(!(::cModbcst $ [0_1_2_3_4_5]), [3], Left(::cModbcst, 1)))    // Modalidade de determinação da BC do ICMS ST. 0=Preço tabelado ou máximo sugerido, 1=Lista Negativa (valor), 2=Lista Positiva (valor);3=Lista Neutra (valor), 4=Margem Valor Agregado (%), 5=Pauta (valor) // Só até o 5 aqui
                     ::cXml+= "</ICMSSN201>"
                Case ::cCsticms $ [202_203] .and. ::cCrt == [1]
                     ::cXml+= "<ICMSSN202>"
                            ::cXml    += ::XmlTag( "orig"     , Iif(!(::cOrig $ [0_1_2_3_4_5_6_7_8]), [0], Left(::cOrig, 1)))
                            ::cXml    += ::XmlTag( "CSOSN"    , Left(::cCsticms, 3))
                            ::cXml    += ::XmlTag( "modBCST"  , Iif(!(::cModbcst $ [0_1_2_3_4_5]), [3], Left(::cModbcst, 1)))    // Modalidade de determinação da BC do ICMS ST. 0=Preço tabelado ou máximo sugerido, 1=Lista Negativa (valor), 2=Lista Positiva (valor);3=Lista Neutra (valor), 4=Margem Valor Agregado (%), 5=Pauta (valor) // Só até o 5 aqui
                     ::cXml+= "</ICMSSN202>"
                Case ::cCsticms == [500] .and. ::cCrt == [1]
                     ::cXml+= "<ICMSSN500>"
                            ::cXml    += ::XmlTag( "orig"           , Iif(!(::cOrig $ [0_1_2_3_4_5_6_7_8]), [0], Left(::cOrig, 1)))
                            ::cXml    += ::XmlTag( "CSOSN"          , Left(::cCsticms, 3))
                            ::cXml    += ::XmlTag( "vBCSTRet"       , 0)
                            ::cXml    += ::XmlTag( "pST"            , 0, 4)
                            ::cXml    += ::XmlTag( "vICMSSubstituto", 0)
                            ::cXml    += ::XmlTag( "vICMSSTRet"     , 0)
                            ::cXml    += ::XmlTag( "pRedBCEfet"     , 0, 4)
                            ::cXml    += ::XmlTag( "vBCEfet"        , 0)
                            ::cXml    += ::XmlTag( "pICMSEfet"      , 0, 4)
                            ::cXml    += ::XmlTag( "vICMSEfet"      , 0)
                      ::cXml+= "</ICMSSN500>"
                Case ::cCsticms == [900] .and. (::cCrt == [1] .or. ::cCrt == [4])
                     ::cXml+= "<ICMSSN900>"
                            // Verifica se tem valor do ICMS
                            ::cXml    += ::XmlTag( "orig"  , Iif(!(::cOrig $ [0_1_2_3_4_5_6_7_8]), [0], Left(::cOrig, 1)))
                            ::cXml    += ::XmlTag( "CSOSN" , Left(::cCsticms, 3))
                            If ::nVicms # 0
                               ::cXml    += ::XmlTag( "modBC"       , Iif(!(::cModbc $ [0_1_2_3]), [0], Left(::cModbc, 1)))      // Modalidade de determinação da BC do ICMS. 0=Margem Valor Agregado (%); 1=Pauta (Valor);2=Preço Tabelado Máx. (valor); 3=Valor da operação.
                               ::cXml    += ::XmlTag( "vBC"         , ::nVbc)
                               ::cXml    += ::XmlTag( "pICMS"       , ::nPicms, 4)
                               ::cXml    += ::XmlTag( "vICMS"       , Iif( ::nVicms # 0, ::nVicms, ::nVicms:= Round(::nVbc * (::nPicms / 100), 2) ) )
                               ::cXml    += ::XmlTag( "modBCST"     , Iif(!(::cModbcst $ [0_1_2_3_4_5]), [3], Left(::cModbcst, 1))) // Modalidade de determinação da BC do ICMS ST. 0=Preço tabelado ou máximo sugerido, 1=Lista Negativa (valor), 2=Lista Positiva (valor);3=Lista Neutra (valor), 4=Margem Valor Agregado (%), 5=Pauta (valor) // Só até o 5 aqui
                               ::cXml    += ::XmlTag( "vBCST"       , ::nVbcst)
                               ::cXml    += ::XmlTag( "pICMSST"     , ::nPicmst, 4)
                               ::cXml    += ::XmlTag( "vICMSST"     , ::nVicmsst:= Round(::nVbcst * (::nPicmst / 100), 2) )
                               ::cXml    += ::XmlTag( "pCredSN"     , ::nPcredsn, 4)
                               ::cXml    += ::XmlTag( "vCredICMSSN" , ::nVcredicmssn)
                               ::nVbc_t  += ::nVbc                                                                               // já acumula o valor da base de cálculo para os totais
                               ::nVbcst_t+= ::nVbcst                                                                             // já acumula o valor dos base de cálculo da subs. tributária para os totais
                               ::nVicms_t+= ::nVicms                                                                             // já acumula o valor do icms para os totais
                            EndIf 
                     ::cXml+= "</ICMSSN900>"
             Endcase

                   // NT 2026.008 - Grupo NB: ICMS previsto no pagamento antecipado.
                   // Somente NF-e modelo 55 nos cenários previstos na Nota Técnica.
                   If ::cModelo == [55] .and. ;
                      ( ::cTpNfdebito == [06] .or. ;
                        Left( AllTrim( ::cAbiTpOperGov ), 1 ) == [4] )
                      ::cXml+= "<ICMSPrevistoPagtoAntecip>"
                      ::cXml+= ::XmlTag( "vICMSPrevisto", ::vICMSPrevisto, 2 )
                      ::cXml+= "</ICMSPrevistoPagtoAntecip>"
                   EndIf

                   ::cXml+= "</ICMS>"
   EndIf
Return (Nil)

* --------------------> Metodo para gerar a tag do ICMS NA <------------------ *
METHOD fCria_ProdutoIcms_Na()  //Grupo NA. ICMS para a UF de destino
   If !Empty(::nVbcufdest)
      ::cXml+= "<ICMSUFDest>"
             ::cXml           += ::XmlTag( "vBCUFDest"      , ::nVbcufdest)                                                      // Valor da BC do ICMS na UF de destino
             ::cXml           += ::XmlTag( "vBCFCPUFDest"   , ::nVbcfcpufdest)                                                   // Valor da Base de Cálculo do FCP na UF de destino. (Incluído na NT2016.002)
             ::cXml           += ::XmlTag( "pFCPUFDest"     , ::nPfcpufdest, 4)                                                  // Percentual adicional inserido na alíquota interna da UF de destino, relativo ao Fundo de Combate à Pobreza (FCP) naquela UF
             ::cXml           += ::XmlTag( "pICMSUFDest"    , ::nPicmsufdest, 4)                                                 // Alíquota adotada nas operações internas na UF de destino para o produto / mercadoria. A alíquota do Fundo de Combate a Pobreza, se existente para o produto / mercadoria, deve ser informada no campo próprio (pFCPUFDest) não devendo ser somada à essa alíquota interna.
             ::cXml           += ::XmlTag( "pICMSInter"     , ::nPicmsinter)                                                     // Alíquota interestadual das UF envolvidas: - 4% alíquota interestadual para produtos importados; - 7% para os Estados de origem do Sul e Sudeste (exceto ES), destinado para os Estados do Norte, Nordeste, Centro- Oeste e Espírito Santo; - 12% para os demais casos.
             ::cXml           += ::XmlTag( "pICMSInterPart" , ::nPicmsinterpart, 4)                                              // Percentual de ICMS Interestadual para a UF de destino: - 40% em 2016; - 60% em 2017; - 80% em 2018; - 100% a partir de 2019.
             ::cXml           += ::XmlTag( "vFCPUFDest"     , ::nVfcpufdest)                                                     // Valor do ICMS relativo ao Fundo de Combate à Pobreza (FCP) da UF de destino. (Atualizado na NT2016.002)
             ::cXml           += ::XmlTag( "vICMSUFDest"    , ::nVicmsufdest)                                                    // Valor do ICMS Interestadual para a UF de destino, já considerando o valor do ICMS relativo ao Fundo de Combate à Pobreza naquela UF.
             ::cXml           += ::XmlTag( "vICMSUFRemet"   , ::nVicmsufremet)                                                   // Valor do ICMS Interestadual para a UF do remetente. Nota: A partir de 2019, este valor será zero.
             ::nVfcpufdest_t  += ::nVfcpufdest                                                                                   // já acumula o valor para os totais
             ::nVicmsufdest_t += ::nVicmsufdest                                                                                  // já acumula o valor para os totais
             ::nVicmsufremet_t+= ::nVicmsufremet                                                                                 // já acumula o valor para os totais
      ::cXml+= "</ICMSUFDest>"
   EndIf 
   
Return (Nil)

* --------------------> Metodo para gerar a tag do IPI <---------------------- *
METHOD fCria_ProdutoIpi()
   If ( ::nVbcipi > 0 .or. !Empty(::cCstipint) ) .and. ::cModelo == [55]
      ::cXml+= "<IPI>"
             ::cXml+= ::XmlTag( "cEnq" , Left(::cCenq, 3))

             If ::cCstipi $ [00_49_50_99]
                ::cXml+= "<IPITrib>"                                                                                             // Grupo do CST 00, 49, 50 e 99
                       ::cXml   += ::XmlTag( "CST"  , Iif(!(::cCstipi $ [00_49_50_99]), [00], Left(::cCstipi, 2)))               // Código da situação tributária do IPI 00=Entrada com recuperação de crédito 49=Outras entradas 50=saída tributada 99=Outras saídas
                       ::cXml   += ::XmlTag( "vBC"  , ::nVbcipi)
                       ::cXml   += ::XmlTag( "pIPI" , ::nPipi, 4)
                       ::cXml   += ::XmlTag( "vIPI" , ::nVipi:= Round(::nVbcipi * (::nPipi / 100), 2))
                       ::nVipi_t+= ::nVipi                                                                                       // já acumula o valor dos produtos para os totais
                ::cXml+= "</IPITrib>"
             EndIf 

             If ::cCstipint $ [01_02_03_04_51_52_53_54_55]
                ::cXml+= "<IPINT>"
                       ::cXml+= ::XmlTag( "CST"  , Left(::cCstipint, 2))                                                         // Código da situação tributária do IPI 01=Entrada tributada com alíquota zero 02=Entrada isenta 03=Entrada não-tributada 04=Entrada imune 05=Entrada com suspensão 51=saída tributada com alíquota zero 52=saída isenta 53=saída não-tributada 54=saída imune 55=saída com suspensão
                ::cXml+= "</IPINT>"
             EndIf 
      ::cXml+= "</IPI>"   
   EndIf 
Return (Nil)

* ------------------> Metodo para gerar a tag IS = Imposto Seletivo <--------- *
METHOD fCria_ProdutoIs()                                                                                                         // Reforma tributária
   If !Empty(::cClasstribis)
      ::cXml+= "<IS>"
             ::cXml  += ::XmlTag( "CSTIS"        , Left(::cClasstribis, 3))                                                      // Utilizar tabela CÓDIGO DE CLASSIFICAÇÃO Tributária DO IMPOSTO SELETIVO
             ::cXml  += ::XmlTag( "cClassTribIS" , Left(::cClasstribis, 6))                                                      // Utilizar tabela CÓDIGO DE CLASSIFICAÇÃO Tributária DO IMPOSTO SELETIVO
             ::cXml  += ::XmlTag( "vBCIS"        , ::nVbcis)                                                                     // Valor da Base de Cálculo do Imposto Seletivo
             ::cXml  += ::XmlTag( "pIS"          , ::nPisis)                                                                     // Alíquota do Imposto Seletivo
             ::cXml  += ::XmlTag( "pISEspec"     , ::nPisespec, 4)                                                               // Alíquota específica por unidade de medida apropriada
             ::cXml  += ::XmlTag( "uTrib"        , Left(::cUtrib_is, 6))                                                         // Unidade de Medida Tributável
             ::cXml  += ::XmlTag( "qTrib"        , ::nQtrib_is, 4)                                                               // Quantidade Tributável
             ::cXml  += ::XmlTag( "vIS"          , ::nVis:= Round((::nVbcis * (::nPisis/100)) + (::nQtrib_is * (::nPisespec/100)), 2))                 // Valor do Imposto Seletivo
             ::nVis_t+= ::nVis
      ::cXml+= "</IS>"
   EndIf 
Return (Nil)

* ----------------------> Metodo para gerar a tag IBSCBS <-------------------- *
METHOD fCria_ProdutoIbscbs()  // Reforma tributária
   If !Empty(::cCclasstrib)
      ::cXml+= "<IBSCBS>"
             ::cXml+= ::XmlTag( "CST"       , Left(::cCclasstrib, 3))
             ::cXml+= ::XmlTag( "cClassTrib", Left(::cCclasstrib, 6))
                       
             If !(Left(::cCclasstrib, 3) $ [400_410_510]) //.and. ::cCrt == [3]  // CRT # 3 (Simples nacional por enquanto não tem IBS/CBS), CSTs 400/410/510 não tem alíquota de IBS/CBS e portanto não gera a tag
                If Left(::cCclasstrib, 3) $ [000_200_620] .or. (Left(::cCclasstrib, 3) $ [550_800] .and. ::cModelo # [65])
                   ::cXml+= "<gIBSCBS>"
                          ::nVbcibs:= ::nVprod + ::nVServs + ::nVFrete + ::nVSeg + ::nVOutro + ::nVii - ::nVDesc - ::nVpis - ::nVCofins - ::nVicms - ::nVicmsufdest - ::nVfcp - ::nVfcpufdest - Round(::nMonoBas * ::nMonoAliq, 2) - ::nVissqn + ::nVis
                          ::cXml+= ::XmlTag( "vBC" , ::nVbcibs)
                          ::nVbcibscbs_t+= ::nVbcibs                                                                                 // já acumula o valor para os totais

                          ::fCria_IBSUF()      

                          ::fCria_IBSMun()

                          ::fCria_CBS()
  
                          ::fTrata_TribRegular()      

                          ::fTrata_CreditoPresumido()      
                   ::cXml+= "</gIBSCBS>"
                EndIf
             EndIf 
      ::cXml+= "</IBSCBS>"

      ::fCria_Gibscbsmono()

      ::fCria_Gtransfcredito()
   EndIf
Return (Nil)

* ----------------------> Metodo para gerar a tag IBSUF <--------------------- *
METHOD fCria_IBSUF() // Alterado por : Alterado por : Jair Barreto  data : 23/01/2026
   ::cXml+= "<gIBSUF>"
          ::cXml+= ::XmlTag( "pIBSUF" , ::nPibsuf, 4)

          ::fTrata_Diferimento([UF])

          ::fTrata_TributoDevolvido([UF])

          ::fTrata_Reducao([UF])

          ::cXml+= ::XmlTag( "vIBSUF" , ::nVibsuf:= Round(::nVbcibs * (::nPibsuf/100), 2) )
          ::nVibsufgibsuf_t += ::nVibsuf
   ::cXml+= "</gIBSUF>"
Return (Nil)

* ----------------------> Metodo para gerar a tag IBSMUN <-------------------- *
METHOD fCria_IBSMun() // Alterado por : Alterado por : Jair Barreto  data : 23/01/2026
   ::cXml+= "<gIBSMun>"
          ::cXml+= ::XmlTag( "pIBSMun" , ::nPibsmun, 4)
      
          ::fTrata_Diferimento([MUN])

          ::fTrata_TributoDevolvido([MUN])
      
          ::fTrata_Reducao([MUN])

          ::cXml+= ::XmlTag( "vIBSMun" , ::nVibsmun:= Round(::nVbcibs * (::nPibsmun/100), 2) )
          ::nVibsmungibsmun_t+= ::nVibsmun                                                                    // já acumula o valor para os totais
    ::cXml+= "</gIBSMun>"
    ::cXml+= ::XmlTag( "vIBS" , ::nVibsuf + ::nVibsmun )

 ***   ::nVibsufgibsuf_t+= ::nVibsmun                                                                            // já acumula o valor para os totais
Return (Nil)

* ----------------------> Metodo para gerar a tag CBS <----------------------- *
METHOD fCria_CBS()   // Alterado por : Alterado por : Jair Barreto  data : 23/01/2026
   If !Empty(::cIndAlcZfmCbs)
      ::cXml+= ::XmlTag( 'indALCZFMCBS', Left(::cIndAlcZfmCbs, 1))

      If ::nVcredPresZfm # 0
         ::cXml+= ::XmlTag( 'vCredPresZFM', ::nVcredPresZfm)
      EndIf
   Endif

   ::cXml+= "<gCBS>"
          ::cXml+= ::XmlTag( "pCBS" , ::nPcbs, 4)
      
          ::fTrata_Diferimento([CBS])
      
          ::fTrata_TributoDevolvido([CBS])
     
          ::fTrata_Reducao([CBS])
     
          ::cXml       += ::XmlTag( "vCBS" , ::nVcbs:= Round(::nVbcibs * (::nPcbs/100), 2) )
          ::nVcbsgcbs_t+= ::nVcbs                                                                             // já acumula o valor para os totais

   ::cXml+= "</gCBS>"
Return (Nil)

* ----------------------> Metodo para gerar a tag Tributo Devolvido <--------- *
METHOD fTrata_TributoDevolvido(cTipo)
   Do Case
      Case cTipo == [UF] .and. ::nVdevtribgibuf # 0
           ::cXml+= "<gDevTrib>"
                  ::cXml             += ::XmlTag( "vDevTrib" , ::nVdevtribgibuf)
                  ::nVdevtribgibsuf_t+= ::nVdevtribgibuf                                                    // já acumula o valor para os totais
           ::cXml+= "</gDevTrib>"
      Case cTipo == [MUN] .and. ::nVdevtribgibsmun # 0
           ::cXml+= "<gDevTrib>"
                  ::cXml+= ::XmlTag( "vDevTrib"  , ::nVdevtribgibsmun)
                  ::nVdevtribgibsmun_t+= ::nVdevtribgibsmun                                                 // já acumula o valor para os totais
           ::cXml+= "</gDevTrib>"
      Case cTipo == [CBS] .and. ::nVdevtribgcbs # 0
           ::cXml+= "<gDevTrib>"
                  ::cXml+= ::XmlTag( "vDevTrib" , ::nVdevtribgcbs)
                  ::nVdevtribgcbs_t+= ::nVdevtribgcbs                                                         // já acumula o valor para os totais
           ::cXml+= "</gDevTrib>"
   Endcase
Return (Nil)

* ----------------------> Metodo para gerar a tag Diferimento <--------------- *
METHOD fTrata_Diferimento(cTipo)       // Alterado por : Jair Barreto  data : 23/01/2026
   If Left(::cCclasstrib, 3) == [510]
      Do Case
         Case cTipo == [UF] .and. ::nPdifgibuf # 0
              ::cXml+= "<gDif>"
                     ::cXml         += ::XmlTag( "pDif" , ::nPdifgibuf, 4)
                     ::cXml         += ::XmlTag( "vDif" , Round(::nVbcibs * (::nPibsuf/100) * (::nPdifgibuf/100), 2) )
                     ::nVdifgibsuf_t+= Round(::nVbcibs * (::nPibsuf/100) * (::nPdifgibuf/100), 2)              // já acumula o valor para os totais
              ::cXml+= "</gDif>"
         Case cTipo == [MUN] .and. ::nPdifgibsmun # 0
              ::cXml+= "<gDif>"
                     ::cXml           += ::XmlTag( "pDif" , ::nPdifgibsmun, 4)
                     ::cXml           += ::XmlTag( "vDif" , Round(::nVbcibs * (::nPibsmun/100) * (::nPdifgibsmun/100), 2) ) 
                     ::nVdDifgibsmun_t+= Round(::nVbcibs * (::nPibsmun/100) * (::nPdifgibsmun/100), 2)         // já acumula o valor para os totais
              ::cXml+= "</gDif>"
         Case cTipo == [CBS] .and. ::nPpDifgcbs # 0
              ::cXml+= "<gDif>"
                     ::cXml+= ::XmlTag( "pDif" , ::nPpDifgcbs, 4)
                     ::cXml+= ::XmlTag( "vDif" , Round(::nVbcibs * (::nPcbs/100) * (::nPpDifgcbs/100), 2) )  
              ::cXml+= "</gDif>"
      Endcase
   EndIf
Return (Nil)

* ----------------------> Metodo para gerar a tag Redução <------------------ *
METHOD fTrata_Reducao(cTipo)          // Alterado por : Jair Barreto  data : 23/01/2026
   If Left(::cCclasstrib, 3) == [200]
      Do Case
         Case cTipo == [UF] .and. ::nPredaliqgibuf # 0
              ::cXml+= "<gRed>"
                     ::cXml+= ::XmlTag( "pRedAliq"  , ::nPredaliqgibuf, 4)
                     ::cXml+= ::XmlTag( "pAliqEfet" , (::nPibsuf/100) * (1 - (::nPredaliqgibuf/100)), 4)
              ::cXml+= "</gRed>"
         Case cTipo == [MUN] .and. ::nPredaliqibsmun # 0
              ::cXml+= "<gRed>"
                     ::cXml+= ::XmlTag( "pRedAliq"  , ::nPredaliqibsmun, 4)
                     ::cXml+= ::XmlTag( "pAliqEfet" , (::nPibsmun/100) * (1 - (::nPredaliqibsmun/100)), 4)
              ::cXml+= "</gRed>"
         Case cTipo == [CBS] .and. ::nPredaliqgcbs # 0
              ::cXml+= "<gRed>"
                     ::cXml+= ::XmlTag( "pRedAliq"  , ::nPredaliqgcbs, 4)
                     ::cXml+= ::XmlTag( "pAliqEfet" , (::nPcbs/100) * (1 - (::nPredaliqgcbs/100)), 4)
              ::cXml+= "</gRed>"
      Endcase
   EndIf
Return (Nil)

* ----------------------> Metodo para gerar a tag Transferencia de Credito <-- *
METHOD fCria_Gtransfcredito()    // Alterado por : Jair Barreto  data : 23/01/2026
   If Left(::cCclasstrib, 3) == [800] .and. ::cFinnfe == [6]
      ::cXml+= "<gTransfCred>"
             ::cXml+= ::XmlTag( "vIBS" , ::nVibs_c )
             ::cXml+= ::XmlTag( "vCBS" , ::nVcbs_c )
      ::cXml+= "</gTransfCred>"
   EndIf
Return (Nil)

* ----------------------> Metodo para gerar a tag Credito Presumido <--------- *
METHOD fTrata_CreditoPresumido()
   If ::cModelo == [55]
      // --- IBS ---
      If !Empty(::cCredPresgibs) .and. ::cCredPresgibs $ [1_2_3_4_5]
         ::cXml+= "<gIBSCredPres>"
                ::cXml += ::XmlTag( "cCredPres" , Left(::cCredPresgibs, 2))
                ::cXml += ::XmlTag( "pCredPres" , ::nPcredpresgibs, 4)
                // xs:choice: somente vCredPres OU vCredPresCondSus
                If ::nVcredprescondsusibs # 0
                   // Credito com suspensao condicional (ex.: exportacao pendente)
                   ::cXml += ::XmlTag( "vCredPresCondSus" , ::nVcredprescondsusibs)
                   ::nVcredprescondsusibs_t += ::nVcredprescondsusibs
                Else
                   // Credito presumido imediato
                   ::cXml += ::XmlTag( "vCredPres" , ::nVcredpresgibs:= Round(::nVbcibs * (::nPcredpresgibs/100), 2))
                   ::nVcredpresgibs_t += ::nVcredpresgibs
                EndIf
         ::cXml+= "</gIBSCredPres>"
      EndIf

      // --- CBS ---
      If !Empty(::cCredPrescbs) .and. ::cCredPrescbs $ [1_2_3_4_5]
         ::cXml+= "<gCBSCredPres>"
                ::cXml += ::XmlTag( "cCredPres" , Left(::cCredPrescbs, 2))
                ::cXml += ::XmlTag( "pCredPres" , ::nPcredprescbs, 4)
                // xs:choice: somente vCredPres OU vCredPresCondSus
                If ::nVcredprescondsuscbs # 0
                   // Credito com suspensao condicional
                   ::cXml += ::XmlTag( "vCredPresCondSus" , ::nVcredprescondsuscbs)
                   ::nVcredprescondsuscbs_t += ::nVcredprescondsuscbs
                Else
                   // Credito presumido imediato
                   ::cXml += ::XmlTag( "vCredPres" , ::nVcredprescbs:= Round(::nVbcibs * (::nPcredprescbs/100), 2))
                   ::nVcredprescbs_t += ::nVcredprescbs
                EndIf
         ::cXml+= "</gCBSCredPres>"
      EndIf

   EndIf
Return (Nil)

* ----------------------> Metodo para gerar a tag Tributação Regular <-------- *
METHOD fTrata_TribRegular() // Alterado por : Jair Barreto  data : 23/01/2026
   If Left(::cCclasstrib, 3) == [550] .and. ::nPaliqefetregibsuf # 0
      ::cXml+= "<gTribRegular>"
             ::cXml+= ::XmlTag( "CSTReg"             , Left(::cCclasstribreg, 3))
             ::cXml+= ::XmlTag( "cClassTribReg"      , Left(::cCclasstribreg, 6))
             ::cXml+= ::XmlTag( "pAliqEfetRegIBSUF"  , ::nPaliqefetregibsuf, 4)
             ::cXml+= ::XmlTag( "vTribRegIBSUF"      , ::nVtribregibsuf:= Round(::nVbcibs * (::nPaliqefetregibsuf/100), 2) )
             ::cXml+= ::XmlTag( "pAliqEfetRegIBSMun" , ::nPaliqefetregibsMun, 4)
             ::cXml+= ::XmlTag( "vTribRegIBSMun"     , ::nVtribregibsMun:= Round(::nVbcibs * (::nPaliqefetregibsmun/100), 2) )
             ::cXml+= ::XmlTag( "pAliqEfetRegCBS"    , ::nPaliqefetregcbs, 4)
             ::cXml+= ::XmlTag( "vTribRegCBS"        , ::nVtribregcbs:= Round(::nVbcibs * (::nPaliqefetregcbs/100), 2) )
      ::cXml+= "</gTribRegular>"
   EndIf
Return (Nil)

* -------------------> Metodo para gerar a tag gIBSCBSMono <------------------ *
METHOD fCria_Gibscbsmono()   // Reforma tributária
   If Left(::cCclasstrib, 3) == [620]
      If ::nQbcmono # 0 .and. ::cIndMono == [1] //.and. ::cCrt == [3]
         ::cXml+= "<gIBSCBSMono>"
                ::cXml       += ::XmlTag( "qBCMono"         , ::nQbcmono)
                ::cXml       += ::XmlTag( "adRemIBS"        , ::nAdremibs, 4)
                ::cXml       += ::XmlTag( "adRemCBS"        , ::nAdremcbs, 4)
                ::cXml       += ::XmlTag( "vIBSMono"        , ::nVibsmono:= Round(::nQbcmono * (::nAdremibs/100), 2) )
                ::cXml       += ::XmlTag( "vCBSMono"        , ::nVcbsmono:= Round(::nQbcmono * (::nAdremcbs/100), 2))
                ::nvIBSMono_t+= ::nVibsmono                                                                                         // já acumula o valor para os totais
                ::nvCBSMono_t+= ::nVcbsmono                                                                                         // já acumula o valor para os totais

                If ::cIndMonoReten == [1]
                   ::cXml            += ::XmlTag( "qBCMonoReten"    , ::nQbcmonoreten, 0)
                   ::cXml            += ::XmlTag( "adRemIBSReten"   , ::nAdremibsreten, 4)
                   ::cXml            += ::XmlTag( "vIBSMonoReten"   , ::nVIbsmonoreten:= Round(::nQbcmonoreten * (::nAdremibsreten/100), 2) )
                   ::cXml            += ::XmlTag( "adRemCBSReten"   , ::nAdremcbsreten, 4)
                   ::cXml            += ::XmlTag( "vCBSMonoReten"   , ::nVcbsmonoreten:= Round(::nQbcmonoreten * (::nAdremcbsreten/100), 2) )
                   ::nvIBSMonoReten_t+= ::nVibsmonoreten                                                                            // já acumula o valor para os totais
                   ::nvCBSMonoReten_t+= ::nVcbsmonoreten                                                                            // já acumula o valor para os totais
                EndIf

                If ::cIndMonoRet == [1]
                   ::cXml          += ::XmlTag( "qBCMonoRet"      , ::nQbcmonoret, 0)
                   ::cXml          += ::XmlTag( "adRemIBSRet"     , ::nAdremibsret, 4)
                   ::cXml          += ::XmlTag( "vIBSMonoRet"     , ::nVibsmonoret:= Round(::nQbcmonoret * (::nAdremibsret/100), 2) )
                   ::cXml          += ::XmlTag( "adRemCBSRet"     , ::nAdremcbsret, 4)
                   ::cXml          += ::XmlTag( "vCBSMonoRet"     , ::nVcbsmonoret:= Round(::nQbcmonoret * (::nAdremcbsret/100), 2) )
                   ::nvIBSMonoRet_t+= ::nVibsmonoret                                                                                // já acumula o valor para os totais
                   ::nvCBSMonoRet_t+= ::nVcbsmonoret                                                                                // já acumula o valor para os totais
                EndIf

                If ::cIndMonoDif == [1]
                   ::cXml+= ::XmlTag( "pDifIBS"         , ::nPdifibs, 4)                                                            // Percentual do diferimento do imposto monofásico. A ser aplicado em vIBSMono.
                   ::cXml+= ::XmlTag( "vIBSMonoDif"     , ::nVibsmonodif)                                                           // Valor do IBS monofásico diferido. A ser deduzido do valor do IBS. 
                   ::cXml+= ::XmlTag( "pDifCBS"         , ::nPdifcbs, 4)                                                            // Percentual do diferimento do imposto monofásico. A ser aplicado em vCBSMono
                   ::cXml+= ::XmlTag( "vCBSMonoDif"     , ::nVcbsmonodif)                                                           // Valor da CBS Monofásica diferida. A ser deduzido do valor da CBS
                   ::cXml+= ::XmlTag( "vTotIBSMonoItem" , ::nVtotibsmonoItem)                                                       // Total de IBS Monofásico. 
                   ::cXml+= ::XmlTag( "vTotCBSMonoItem" , ::nVtotcbsmonoItem)                                                       // Total da CBS Monofásica. 
                EndIf
         ::cXml+= "</gIBSCBSMono>"
      EndIf
   EndIf 
Return (Nil)

* ----------------> Metodo para gerar as tags do PIS e COFINS <--------------- *
METHOD fCria_ProdutoPisCofins()                                                                                                  // Marcelo Brigatti
   If Len( AllTrim( ::cCstPis ) ) > 0 .or. !Empty(::cCstPis)
             ::cXml+= "<PIS>"
                   ::cXml+= "<PISAliq>"
                         ::cXml   += ::XmlTag( "CST"     , Iif(!(::cCstPis $ [01_02]), [01], Left(::cCstPis, 2)))                // 01=operação Tributável (base de cálculo = valor da operação alíquota normal (cumulativo/não cumulativo));  02=operação Tributável (base de cálculo = valor da operação (alíquota diferenciada))
                         ::cXml   += ::XmlTag( "vBC"     , ::nBcPis )                   
                         ::cXml   += ::XmlTag( "pPIS"    , ::nAlPis, 4 )                 
                         ::cXml   += ::XmlTag( "vPIS"    , ::nVpis:= Round(::nBcPis * (::nAlPis / 100), 2) ) 
                         ::nVpis_t+= ::nVpis                                                                                     // já acumula o valor do PIS para os totais
                   ::cXml+= "</PISAliq>"
             ::cXml+= "</PIS>"
             ::cXml+= "<COFINS>"
                   ::cXml+= "<COFINSAliq>"
                         ::cXml      += ::XmlTag( "CST"     , Iif(!(::cCstCofins $ [01_02]), [01], Left(::cCstCofins, 2)))
                         ::cXml      += ::XmlTag( "vBC"     , ::nBcCofins )                   
                         ::cXml      += ::XmlTag( "pCOFINS" , ::nAlCofins, 4 )                
                         ::cXml      += ::XmlTag( "vCOFINS" , ::nVCofins:= Round(::nBcCofins * (::nAlCofins / 100), 2) )
                         ::nVCofins_t+= ::nVCofins                                                                               // já acumula o valor do COFINS para os totais
                   ::cXml+= "</COFINSAliq>"
             ::cXml+= "</COFINS>"
   ElseIf Len( AllTrim( ::cCstPisqtd ) ) > 0 .or. !Empty(::cCstPisqtd)
             ::cXml+= "<PIS>"
                   ::cXml+= "<PISQtde>"
                         ::cXml   += ::XmlTag( "CST"       , Iif(!(::cCstPisqtd $ [03]), [03], Left(::cCstPisqtd, 2)))           // operação Tributável (base de cálculo = quantidade vendida x alíquota por unidade de produto)
                         ::cXml   += ::XmlTag( "qBCProd"   , ::nQcom )                                                           // Quantidade do produto vendida
                         ::cXml   += ::XmlTag( "vAliqProd" , ::nAlPis, 4 )                
                         ::cXml   += ::XmlTag( "vPIS"      , ::nVpis:= Round(::nQcom * (::nAlPis / 100), 2) )
                         ::nVpis_t+= ::nVpis                                                                                     // já acumula o valor do PIS para os totais
                   ::cXml+= "</PISAQtde>"
             ::cXml+= "</PIS>"
             ::cXml+= "<COFINS>"
                   ::cXml+= "<COFINSQtde>"
                         ::cXml      += ::XmlTag( "CST"       , Iif(!(::cCstCofinsqtd $ [03]), [03], Left(::cCstCofinsqtd, 2)))
                         ::cXml      += ::XmlTag( "qBCProd"   , ::nQcom )                                                        // Quantidade do produto vendida
                         ::cXml      += ::XmlTag( "vAliqProd" , ::nAlPis, 4 )                                                                             
                         ::cXml      += ::XmlTag( "vCOFINS"   , ::nVCofins:= Round(::nQcom * (::nAlCofins / 100), 2) )
                         ::nVCofins_t+= ::nVCofins                                                                               // já acumula o valor do COFINS para os totais
                   ::cXml+= "</COFINSQtde>"
             ::cXml+= "</COFINS>"
   ElseIf Len( AllTrim( ::cCstPisnt ) ) > 0 .or. !Empty(::cCstPisnt)
             ::cXml+= "<PIS>"
                   ::cXml+= "<PISNT>"
                         ::cXml+= ::XmlTag( "CST"       , Iif(!(::cCstPisnt $ [04_05_06_07_08_09]), [04], Left(::cCstPisnt, 2))) // Código de Situação Tributária do PIS 04=operação Tributável (tributação monofásica (alíquota zero)); 05=operação Tributável (Substituição Tributária); 06=operação Tributável (alíquota zero); 07=operação Isenta da Contribuição; 08=operação Sem Incidência da Contribuição; 09=operação com Suspensão da Contribuição;
                   ::cXml+= "</PISNT>"
             ::cXml+= "</PIS>"
             ::cXml+= "<COFINS>"
                   ::cXml+= "<COFINSNT>"
                         ::cXml+= ::XmlTag( "CST"       , Iif(!(::cCstCofinsnt $ [04_05_06_07_08_09]), [04], Left(::cCstCofinsnt, 2))) 
                   ::cXml+= "</COFINSNT>"
             ::cXml+= "</COFINS>"
   ElseIf Len( AllTrim( ::cCstPisoutro ) ) > 0 .or. !Empty(::cCstPisoutro)
             ::cXml+= "<PIS>"
                   ::cXml+= "<PISOutr>"
                         ::cXml   += ::XmlTag( "CST"     , Iif(!(::cCstPisoutro $ [49_50_51_52_53_54_55_56_60_61_62_63_64_65_66_67_70_71_72_73_74_75_98_99]), [49], Left(::cCstPisoutro, 2))) // Código de Situação Tributária do PIS
                         ::cXml   += ::XmlTag( "vBC"     , ::nBcPis )                   
                         ::cXml   += ::XmlTag( "pPIS"    , ::nAlPis, 4 )                 
                         ::cXml   += ::XmlTag( "vPIS"    , ::nVpis:= Round(::nBcPis * (::nAlPis / 100), 2) ) 
                         ::nVpis_t+= ::nVpis                                                                                     // já acumula o valor do PIS para os totais
                   ::cXml+= "</PISOutr>"
             ::cXml+= "</PIS>"
             ::cXml+= "<COFINS>"
                   ::cXml+= "<COFINSOutr>"
                         ::cXml      += ::XmlTag( "CST"       , Iif(!(::cCstCofinsoutro $ [49_50_51_52_53_54_55_56_60_61_62_63_64_65_66_67_70_71_72_73_74_75_98_99]), [49], Left(::cCstCofinsoutro, 2))) 
                         ::cXml      += ::XmlTag( "vBC"       , ::nBcCofins )                   
                         ::cXml      += ::XmlTag( "pCOFINS"   , ::nAlCofins, 4 )                
                         ::cXml      += ::XmlTag( "vCOFINS"   , ::nVCofins:= Round(::nBcCofins * (::nAlCofins / 100), 2) )
                         ::nVCofins_t+= ::nVCofins                                                                               // já acumula o valor do COFINS para os totais
                   ::cXml+= "</COFINSOutr>"
             ::cXml+= "</COFINS>"
   EndIf  
Return (Nil)

* ---------------> Metodo para gerar a tag de Totais da NFe <----------------- *
METHOD fCria_Totais()
   ::cXml+= "<total>"
          ::cXml+= "<ICMSTot>"
                 ::cXml+= ::XmlTag( "vBC"          , ::nVbc_t)
                 ::cXml+= ::XmlTag( "vICMS"        , ::nVicms_t)
                 ::cXml+= ::XmlTag( "vICMSDeson"   , ::nVicmsdeson_t)

                 If !Empty(::nVfcpufdest_t)
                    ::cXml+= ::XmlTag( "vFCPUFDest"  , ::nVfcpufdest_t)                                                          // Complementa o Cálculo com a Diferença de ICMS
                 EndIf

                 If !Empty(::nVicmsufdest_t)
                    ::cXml+= ::XmlTag( "vICMSUFDest" , ::nVicmsufdest_t)                                                         // Complementa o Cálculo com a Diferença de ICMS
                 EndIf

                 If !Empty(::nVicmsufremet_t)
                    ::cXml+= ::XmlTag( "vICMSUFRemet", ::nVicmsufremet_t)                                                        // Complementa o Cálculo com a Diferença de ICMS
                 EndIf

                 ::cXml+= ::XmlTag( "vFCP"         , ::nVfcp_t)                                                                  // Campo referente a FCP Para versão 4.0
                 ::cXml+= ::XmlTag( "vBCST"        , ::nVbcst_t)
                 ::cXml+= ::XmlTag( "vST"          , ::nVst_t)
                 ::cXml+= ::XmlTag( "vFCPST"       , ::nVfcpst_t)                                                                // Campo referente a FCP Para versão 4.0
                 ::cXml+= ::XmlTag( "vFCPSTRet"    , ::nVfcpstret_t)                                                             // Campo referente a FCP Para versão 4.0

                 // *** INFO-11: ICMS Monofasico - qBCMono/vICMSMono (CST 02/15/71) ***
                 If ::nQbcmono_t # 0
                    ::cXml+= ::XmlTag( "qBCMono"  , ::nQbcmono_t)
                    ::cXml+= ::XmlTag( "vICMSMono", ::nVicmsmono_t)
                 EndIf

                 // *** INFO-11: ICMS Monofasico retido - qBCMonoReten/vICMSMonoReten (CST 15) ***
                 If ::nQbcmonoreten_t # 0
                    ::cXml+= ::XmlTag( "qBCMonoReten"  , ::nQbcmonoreten_t)
                    ::cXml+= ::XmlTag( "vICMSMonoReten", ::nVicmsmonoreten_t)
                 EndIf

                 If ::nMonoBas # 0
                    ::cXml+= ::XmlTag( "qBCMonoRet"   , ::nMonoBas)
                    ::cXml+= ::XmlTag( "vICMSMonoRet" , Round(::nMonoBas * ::nMonoAliq, 2))
                 EndIf 

                 ::cXml+= ::XmlTag( "vProd"        , ::nVprod_t)                                                                 // If(::cFinnfe == [1], 0, ::nVprod_t))
                 ::cXml+= ::XmlTag( "vFrete"       , ::nVFrete_t)
                 ::cXml+= ::XmlTag( "vSeg"         , ::nVSeg_t)
                 ::cXml+= ::XmlTag( "vDesc"        , ::nVDesc_t)

                 // --- NOVO: NT 2026.008 - Valor Total Líquido ---
                 If !Empty(::vProdLiqTot)
                    ::cXml+= ::XmlTag( "vProdLiqTot", ::vProdLiqTot)
                 Elseif !Empty(::vProdLiqTot_t)
                    ::cXml+= ::XmlTag( "vProdLiqTot", ::vProdLiqTot_t)
                 EndIf
                 // -----------------------------------------------

                 ::cXml+= ::XmlTag( "vII"          , ::nVii_t)
                 ::cXml+= ::XmlTag( "vIPI"         , ::nVipi_t)
                 ::cXml+= ::XmlTag( "vIPIDevol"    , ::nVipidevol_t)        
                 ::cXml+= ::XmlTag( "vPIS"         , ::nVpis_t)
                 ::cXml+= ::XmlTag( "vCOFINS"      , ::nVCofins_t)
                 ::cXml+= ::XmlTag( "vOutro"       , ::nVOutro_t)
         
                 If ::nVnf == 0
                    ::cXml+= ::XmlTag( "vNF"       , ::nVnf:= ::nVprod_t - ::nVDesc_t - ::nVicmsdeson_t + ::nVst_t + ::nVfcpst_t + ::nVFrete_t + ::nVSeg_t + ::nVOutro_t + ::nVii_t + ::nVipi_t + ::nVipidevol_t)

                    If ::cTpOp == [2]                                                                                            // Exceção 1: Faturamento direto de veículos novos: Se informada operação de Faturamento Direto para veículos novos (tpOp = 2, id:J02): 
                       ::cXml+= ::XmlTag( "vNF"    , ::nVnf:= ::nVprod_t - ::nVDesc_t - ::nVicmsdeson_t + ::nVFrete_t + ::nVSeg_t + ::nVOutro_t + ::nVii_t + ::nVipi_t)
                    EndIf
                 Else
                    ::cXml+= ::XmlTag( "vNF"       , ::nVnf)
                 EndIf

                 If !Empty(::nVtottribt)
                    ::cXml+= ::XmlTag( "vTotTrib"  , ::nVtottribt)
                 EndIf
          ::cXml+= "</ICMSTot>"
   ::cXml+= "</total>"

   ::fCria_TotaisRtc() 
Return (Nil)

* --------------> Metodo para gerar a tag de Total RTC da NFe <--------------- *
METHOD fCria_TotaisRtc()
   If !Empty(::cCclasstrib) .or. !Empty(::cClasstribis)

      If "</total>" $ ::cXml
         ::cXml:= StrTran(::cXml, "</total>", [])  
      EndIf  

      If !Empty(::nVis_t)
         ::cXml+= "<ISTot>"
                ::cXml+= ::XmlTag( "vIS" , ::nVis_t)
         ::cXml+= "</ISTot>"
      EndIf

      If !Empty(::nVdifgibsuf_t)    .or. !Empty(::nVdevtribgibsuf_t)      .or. !Empty(::nVibsufgibsuf_t)   .or. ;                    // Tag só é gerada se houver valores informados nos itens, (Simples nacional não gera a Tag)
         !Empty(::nVdDifgibsmun_t)  .or. !Empty(::nVdevtribgibsmun_t)     .or. !Empty(::nVibsmungibsmun_t) .or. ; 
         !Empty(::nVcredpresgibs_t) .or. !Empty(::nVcredprescondsusibs_t) .or.                                  ;
         !Empty(::nVdifgcbs_t)      .or. !Empty(::nVdevtribgcbs_t)        .or. !Empty(::nVcbsgcbs_t)       .or. !Empty(::nVcredprescbs_t)  .or. !Empty(::nVcredprescondsuscbs_t) .or. ;
         !Empty(::nvIBSMono_t)      .or. !Empty(::nvCBSMono_t)            .or. !Empty(::nvIBSMonoReten_t)  .or. !Empty(::nvCBSMonoReten_t) .or. !Empty(::nvIBSMonoRet_t)         .or. !Empty(::nvCBSMonoRet_t) //.and. ::cCrt == [3]

         ::cXml+= "<IBSCBSTot>"
                ::cXml+= ::XmlTag( "vBCIBSCBS" , ::nVbcibscbs_t)
                ::cXml+= "<gIBS>"
                       ::cXml+= "<gIBSUF>"
                              ::cXml+= ::XmlTag( "vDif"      , ::nVdifgibsuf_t)
                              ::cXml+= ::XmlTag( "vDevTrib"  , ::nVdevtribgibsuf_t)
                              ::cXml+= ::XmlTag( "vIBSUF"    , ::nVibsufgibsuf_t)
                       ::cXml+= "</gIBSUF>"
                  
                       ::cXml+= "<gIBSMun>"
                              ::cXml+= ::XmlTag( "vDif"      , ::nVdDifgibsmun_t)
                              ::cXml+= ::XmlTag( "vDevTrib"  , ::nVdevtribgibsmun_t)
                              ::cXml+= ::XmlTag( "vIBSMun"   , ::nVibsmungibsmun_t)
                       ::cXml+= "</gIBSMun>"
                       ::cXml+= ::XmlTag( "vIBS"             , ::nVibsgibs_t:= ::nVibsufgibsuf_t + ::nVibsmungibsmun_t )
                       ::cXml+= ::XmlTag( "vCredPres"        , ::nVcredpresgibs_t)
                       ::cXml+= ::XmlTag( "vCredPresCondSus" , ::nVcredprescondsusibs_t)
                ::cXml+= "</gIBS>"

                ::cXml+= "<gCBS>"
                       ::cXml+= ::XmlTag( "vDif"             , ::nVdifgcbs_t)
                       ::cXml+= ::XmlTag( "vDevTrib"         , ::nVdevtribgcbs_t)
                       ::cXml+= ::XmlTag( "vCBS"             , ::nVcbsgcbs_t)
                       ::cXml+= ::XmlTag( "vCredPres"        , ::nVcredprescbs_t)
                       ::cXml+= ::XmlTag( "vCredPresCondSus" , ::nVcredprescondsuscbs_t)
                ::cXml+= "</gCBS>"
   
                If !Empty(::nvIBSMono_t) .or. !Empty(::nvCBSMono_t) .or. !Empty(::nvIBSMonoReten_t) .or. !Empty(::nvCBSMonoReten_t) .or. !Empty(::nvIBSMonoRet_t) .or. !Empty(::nvCBSMonoRet_t)
                   ::cXml+= "<gMono>"
                          ::cXml+= ::XmlTag( "vIBSMono"      , ::nvIBSMono_t)
                          ::cXml+= ::XmlTag( "vCBSMono"      , ::nvCBSMono_t)
                          ::cXml+= ::XmlTag( "vIBSMonoReten" , ::nvIBSMonoReten_t)
                          ::cXml+= ::XmlTag( "vCBSMonoReten" , ::nvCBSMonoReten_t)
                          ::cXml+= ::XmlTag( "vIBSMonoRet"   , ::nvIBSMonoRet_t)
                          ::cXml+= ::XmlTag( "vCBSMonoRet"   , ::nvCBSMonoRet_t)
                   ::cXml+= "</gMono>"
                EndIf
         ::cXml+= "</IBSCBSTot>"
      EndIf   

      If !Empty(::nVitemRtc_t)
         ::nvNftot:= ::nVitemRtc_t
         ::cXml+= ::XmlTag( "vNFTot" , ::nvNftot)  // Valor total da NF-e considerando IBS / CBS / IS
      EndIf   

      ::cXml+= "</total>"
   EndIf
Return (Nil)

* ---------------> Metodo para gerar a tag do Transportador <----------------- *
METHOD fCria_Transportadora()
   If ::cModelo # [65]
      ::cXml+= "<transp>"
             ::cXml+= ::XmlTag( "modFrete" , Iif(!(::cModFrete $ [0_1_2_3_4_9]), [0], Left(::cModFrete, 1)))                     // Modalidade do frete 0=Contratação do Frete por conta do Remetente (CIF); 1=Contratação do Frete por conta do Destinatário (FOB); 2=Contratação do Frete por conta de Terceiros; 3=Transporte Próprio por conta do Remetente; 4=Transporte Próprio por conta do Destinatário;9=Sem Ocorrência de Transporte. (Atualizado na NT2016.002)

             If ::cModFrete # [9]
                ::cXml+= "<transporta>"
                       If !Empty(::cXnomet)
                          If !Empty(::cCnpjt) .and. Len(::SoNumeroCnpj(::cCnpjt)) < 14                                           // Pessoa Física - Cpf
                             ::cXml+= ::XmlTag( "CPF"  , Left(::SoNumeroCnpj(::cCnpjt), 11))
       		          Elseif !Empty(::cCnpjt)                                                                                    // Pessoa Juridica - Cnpj
                             ::cXml+= ::XmlTag( "CNPJ" , Left(::SoNumeroCnpj(::cCnpjt), 14))
                          EndIf 

                          ::cXml+= ::XmlTag( "xNome" , Left(::cXnomet, 60))

                          If !Empty(::cIet)
                             ::cXml+= ::XmlTag( "IE" , Left(::SoNumero(::cIet), 14))
                          EndIf 

                          If !Empty(::cXEndert)
                             ::cXml+= ::XmlTag( "xEnder" , Left(::cXEndert, 60))
                          EndIf 

                          If !Empty(::cXmunt)
                             ::cXml+= ::XmlTag( "xMun" , Left(::cXmunt, 60))
                          EndIf 

                          If !Empty(::cUft)
                             ::cXml+= ::XmlTag( "UF" , Left(::cUft, 2))
                          EndIf 
                       Else   
                          ::cXml+= ::XmlTag( "xNome" , [o Proprio])
                       EndIf 
                ::cXml+= "</transporta>"

                If !Empty(::fRetiraSinal(::cPlaca))
                   ::cXml+= "<veicTransp>"
                          ::cXml+= ::XmlTag( "placa" , Left(::fRetiraSinal(::cPlaca), 7))
                          ::cXml+= ::XmlTag( "UF"    , Left(::cUfplacat, 2))

                          If !Empty(::cRntc)
                             ::cXml+= ::XmlTag( "RNTC" , Left(::cRntc, 20))
                          EndIf 
                   ::cXml+= "</veicTransp>"
                EndIf 
             EndIf    

             // Informações de Volumes
             If !Empty(::nQvol) .or. !Empty(::cEsp) .or. !Empty(::cNvol) .or. !Empty(::nPesol) .or. !Empty(::nPesob)
                ::cXml+= "<vol>"
                       If !Empty(::nQvol)
                          ::cXml+= ::XmlTag( "qVol" , ::nQvol, 0)
                       EndIf 
               
                       If !Empty(::cEsp)
                          ::cXml+= ::XmlTag( "esp" , Left(::cEsp, 60))
                       EndIf 

                       If !Empty(::cMarca)
                          ::cXml+= ::XmlTag( "marca" , Left(::cMarca, 60))
                       EndIf 

                       If !Empty(::cNvol)
                          ::cXml+= ::XmlTag( "nVol" , Left(::cNvol, 60))
                       EndIf 

                       If !Empty(::nPesol)
                          ::cXml+= ::XmlTag( "pesoL" , ::nPesol, 3)
                       EndIf 

                       If !Empty(::nPesob)
                          ::cXml+= ::XmlTag( "pesoB" , ::nPesob, 3)
                       EndIf  
                ::cXml+= "</vol>"
             EndIf 
      ::cXml+= "</transp>"
   Else
      ::cXml+= "<transp>"
             ::cXml+= ::XmlTag( "modFrete" , [9])
      ::cXml+= "</transp>"
   EndIf 
Return (Nil)

* ------------------> Metodo para gerar a tag de Cobrança <------------------- *
METHOD fCria_Cobranca()  // Grupo Y. Dados da Cobrança
   If !Empty(::cNfat)
      If !("<cobr>") $ ::cXml
         ::cXml+= "<cobr>" 
      EndIf 
         If !("<fat>") $ ::cXml
            ::cXml+= "<fat>"
                   ::cXml+= ::XmlTag( "nFat"     , Left(::cNfat, 60))                                                            // Número da Fatura
                   ::cXml+= ::XmlTag( "vOrig"    , ::nVorigp)                                                                    // Valor Original da Fatura
         
                   If !Empty(::nVdescp)
                      ::cXml+= ::XmlTag( "vDesc" , ::nVdescp)                                                                    // Valor do desconto
                   EndIf 

                   ::cXml+= ::XmlTag( "vLiq"     , ::nVliqup)                                                                    // Valor Líquido da Fatura
            ::cXml+= "</fat>"
         EndIf 
         If "</fat></cobr><dup>" $ ::cXml
            ::cXml:= StrTran(::cXml, "</fat></cobr><dup>", "</fat><dup>")
         EndIf   

         If !Empty(::nVdup) .and. ::cIndPag # [0]
             ::cXml+= "<dup>"
                    ::cXml+= ::XmlTag( "nDup"  , Left(::cNDup, 60))                                                              // Obrigatória informação do número de parcelas com 3 algarismos, sequenciais e consecutivos. Ex.: “001”,“002”,“003”,... Observação: este padrão de preenchimento será Obrigatório somente a partir de 03/09/2018
                    ::cXml+= ::XmlTag( "dVenc" , ::DateXml(::dDvencp))                                                           // Formato: “AAAA-MM-DD”. Obrigatória a informação da data de vencimento na ordem crescente das datas. Ex.: “2018-06-01”,“2018-07-01”, “2018-08-01”,...
                    ::cXml+= ::XmlTag( "vDup"  , ::nVdup)                                                                        // Valor da Parcela
             ::cXml+= "</dup>"
         
             If !("</vDup></dup></cobr><dup>") $ ::cXml
                ::cXml+= "</cobr>"
             Else
                ::cXml:= StrTran(::cXml, "</dup></cobr>", "</dup>")  
             EndIf 
         EndIf 
      If !("</cobr>") $ ::cXml
         ::cXml+= "</cobr>" 
      EndIf 
   EndIf 
Return (Nil)

* ------------> Metodo para gerar a tag de Pagamentos <----------------------- *
METHOD fCria_Pagamento() // Grupo YA. Informações de Pagamento
   If !("<pag>") $ ::cXml
      ::cXml+= "<pag>" 
   EndIf  

   ::cXml+= "<detPag>" 
          If !(::cTpag $ [90_99]) .and. !Empty(::cIndPag)
             ::cXml+= ::XmlTag( "indPag" , Iif(!(::cIndPag $ [0_1]), [0], Left(::cIndPag, 1)))                                   // Indicação da Forma de Pagamento 0= Pagamento à Vista 1= Pagamento à Prazo (Incluído na NT2016.002)
          EndIf     

          ::cXml+= ::XmlTag( "tPag"      , Iif(!(::cTpag $ [01_02_03_04_05_10_11_12_13_15_16_17_18_19_20_21_22_23_24_90_91_99]), [01], Left(::cTpag, 2)))  // Meio de pagamento 01=Dinheiro 02=Cheque 03=Cartão de Crédito 04=Cartão de Débito 05=Crédito Loja 10=Vale Alimentação 11=Vale Refeição 12=Vale Presente 13=Vale Combustível 15=Boleto Bancário 16=Depósito Bancário 17=Pagamento Instantâneo (PIX) 18=Transferência bancária, Carteira Digital 19=Programa de fidelidade, Cashback, Crédito Virtual, 90= Sem pagamento, 91= Pagamento Posterior, 99=Outros (Atualizado na NT2016.002, NT2020.006)

          If ::cTpag == [99]
             ::cXml+= ::XmlTag( "xPag" , Left(::cXpag, 60))                                                                      // Descrição do meio de pagamento. Preencher informando o meio de pagamento utilizado quando o código do meio de pagamento for informado como 99-outros.
          EndIf  
  
          If ::cTpag # [90]
             ::cXml+= ::XmlTag( "vPag" , ::nVpag)
          Else
             ::cXml+= ::XmlTag( "vPag" , 0)                                                                                      // Valor do Pagamento
          EndIf  

          If ::nTpintegra # 0 // não repete 
             ::cXml+= "<card>"
                    ::cXml+= ::XmlTag( "tpIntegra" , Iif(!(Hb_Ntos(::nTpintegra) $ [1_2]), [1], Hb_Ntos(::nTpintegra, 1)))       // 1=Pagamento integrado com o sistema de automação da empresa (Ex.: equipamento TEF, Comércio Eletrônico) | 2= Pagamento não integrado com o sistema de automação da empresa 

                    If !Empty(::cCnpjpag)
                       ::cXml+= ::XmlTag( "CNPJ"   , Left(::SoNumeroCnpj(::cCnpjpag), 14))                                       // Informar o CNPJ da instituição de pagamento, adquirente ou subadquirente. Caso o pagamento seja processado pelo intermediador da transação, informar o CNPJ deste (Atualizado na NT 2020.006                                                       // CNPJ do Emitente
                    EndIf  
  
                    If !Empty(::cTband)  
                       ::cXml+= ::XmlTag( "tBand"  , Iif(!(::cTband $ [01_02_03_04_05_06_07_08_09_99]), [0], Left(::cTband, 2))) // Bandeira da operadora de cartão de crédito e/ou débito 01=Visa 02=Mastercard 03=American Express 04=Sorocred 05=Diners Club 06=Elo 07=Hipercard 08=Aura 09=Cabal 99=Outros (Atualizado na NT2016.002
                    EndIf  

                    If !Empty(::cAut)
                       ::cXml+= ::XmlTag( "cAut"   , Left(::cAut, 20))                                                           // Identifica o número da autorização da transação da operação com cartão de crédito e/ou débito
                    EndIf  
             ::cXml+= "</card>"
          EndIf   
   ::cXml+= "</detPag>" 

   If !Empty(::nVtroco) // não repete
      ::cXml+= ::XmlTag( "vTroco" , ::nVtroco)                                                                                   // Valor do troco (Incluído na NT2016.002
   EndIf  

   If !("</vPag></detPag></pag><detPag>") $ ::cXml .or. !("</pag>") $ ::cXml
      ::cXml+= "</pag>"
   Else
      ::cXml:= StrTran(::cXml, "</detPag></pag>", "</detPag>")  
   EndIf  

   If "</detPag></pag><detPag>" $ ::cXml
      ::cXml:= StrTran(::cXml, "</detPag></pag><detPag>", "</detPag><detPag>")  
   EndIf

   If !("</pag>") $ ::cXml
      ::cXml+= "</pag>" 
   EndIf  
Return (Nil)

* ------------> Metodo para gerar a tag de Informações Adicionais <----------- *
METHOD fCria_Informacoes()
   ::cXml+= "<infAdic>"
          If ::lComplementar                                                                                                     // Informações DIFAL
             If ::nVIcmsSufDest > 0
                ::cInfFisc+= "DIFAL para UF destino R$ " + NumberXml(::nVIcmsSufDest, 2) + Hb_Eol()
             EndIf 

             If ::nVIcmsSufRemet > 0
                ::cInfFisc+= "DIFAL para UF Origem R$ " + NumberXml(::nVIcmsSufRemet, 2) + Hb_Eol()
             EndIf    

             If !Empty(::nVpis_t)                                                                                                // Destaque valor do PIS/COFINS
                ::cInfFisc+= "Valor de PIS para movimento R$ " + NumberXml(::nVpis_t, 2) + Hb_Eol()
                ::cInfFisc+= "Valor de COFINS para movimento R$ " + NumberXml(::nVCofins_t, 2) + Hb_Eol()
             EndIf 
             If ::cUfd # [EX] .and. !Empty(::cCodDest)
 		::cInfFisc+= "Cód:" + ::cCodDest + Hb_Eol()
             EndIf 
          EndIf 

          If !Empty(AllTrim(::cInfFisc))
             ::cXml+= ::XmlTag( "infAdFisco" , Left(StrTran(::cInfFisc, Hb_Eol(), "; "), 2000))
          EndIf 

          If !Empty(AllTrim(::cInfcpl))
             ::cXml+= ::XmlTag( "infCpl" , Left(StrTran(::cInfcpl, Hb_Eol(), '; '), 5000))
          EndIf 
   ::cXml+= "</infAdic>"

   ::fCria_ProdExporta()
Return (Nil)

* ----------> Metodo para gerar a tag de Declaração de Importação <----------- *
METHOD fCria_ProdImporta()                                                                                                       // Colaboração Rubens Aluotto, Marcelo Brigatti
   If Substr(Alltrim(::cCfop), 1, 1) == [3]
      ::cXml+= "<DI>"
             ::cXml+= ::XmlTag( "nDI" , Left(::cNdi, 12))                                                                        // número do docto de importação DI/DSI/DA - 1-10 C  
             ::cXml+= ::XmlTag( "dDI" , ::DateXml(::dDdi))                                                                       // Data do documento de importação - AAAA-MM-DD
             ::cXml+= ::XmlTag( "xLocDesemb" , Left(::cXlocdesemb, 60))                                                          // Local do Desembarque da importação  
             ::cXml+= ::XmlTag( "UFDesemb" , Left(::cUfdesemb, 2))                                                               // sigla da UF onde ocorreu o desembaraço aduaneiro - 2 C 
             ::cXml+= ::XmlTag( "dDesemb" , ::DateXml(::dDdesemb))                                                               // Data do desembaraço aduaneiro - AAAA-MM-DD
             ::cXml+= ::XmlTag( "tpViaTransp" , Iif(!(Hb_Ntos(::nTpviatransp) $ [1_2_3_4_5_6_7]), [1], Hb_Ntos(::nTpviatransp))) // Via de transporte internacional informada na Declaração de Importação (DI)
                                                                                                                                 // 1 - marítima, 2 - fluvial, 3 - Lacustre, 4 - aérea, 5 - postal, 6 - ferrovia, 7 - rodovia
             If ::nTpviatransp == 1
                ::cXml+= ::XmlTag( "vAFRMM" , ::nVafrmm)                                                                         // valor somente informar no caso do tpViaTransp == 1 ( 15,2 n )
             EndIf 

             ::cXml+= ::XmlTag( "tpIntermedio" , Iif(!(Hb_Ntos(::nTpintermedio) $ [1_2_3]), [1], Hb_Ntos(::nTpintermedio)))      // Forma de importação quanto a intermediação. 1 - importação por conta própria, 2 - importação por conta e ordem, 3 - importação por encomenda
             If !(Empty(::cCnpja)) 
                ::cXml+= ::XmlTag( "CNPJ" , Left(::SoNumeroCnpj(::cCnpja), 14))                                                  // cnpj do adquirinte ou encomendante  </CNPJ>
             EndIf 
             If ::nTpintermedio # 1 .and. ::cUfterceiro # [EX]
                ::cXml+= ::XmlTag( "UFTerceiro" , Left(::cUfterceiro, 2))                                                        // Obrigatória a informação no caso de importação por conta e ordem ou por encomenda. não aceita o valor "EX".
             EndIf 
 
             ::cXml+= ::XmlTag( "cExportador" , Left(::cCexportador, 60))                                                        // código do exportador 1-60 c  

             // For i:= 1 to 100
             If !Empty(::nNadicao)
                ::cXml+= "<adi>"    // BLOCO I
                       ::cXml+= ::XmlTag( "nAdicao" , ::nNadicao, 0)                                                             // número da adicao 1-3
                       ::cXml+= ::XmlTag( "nSeqAdic" , ::nNseqadic, 0)                                                           // número sequencial do ítem dentro da adição 1-3
                       ::cXml+= ::XmlTag( "cFabricante" , Left(::cCfabricante, 60))                                              // Código do fabricante estrangeiro - 1-60 c
                       If ::nVdescdi > 0
                          ::cXml+= ::XmlTag( "vDescDI" , ::nVdescdi)                                                             // Valor do desconto do ítem da DI - adição n 15,2 ( se houver )
                       EndIf    
                       If !(Empty(::cNdraw)) 
                          ::cXml+= ::XmlTag( "nDraw" , Left(::SoNumero(::cNdraw), 11))                                           // O número do Ato Concessório de Suspensão deve ser preenchido com 11 dígitos (AAAANNNNNND) e o número do Ato Concessório de Drawback Isenção deve ser preenchido com 9 dígitos (AANNNNNND). (Observação incluída na NT 2013/005 v. 1.10)
                       EndIf    
                ::cXml+= "</adi>"
             EndIf 
             // Next
       ::cXml+= "</DI>"

       // For i:= 1 to 500
       // Grupo I03. Produtos e Serviços / Grupo de Exportação
       If !Empty(::cNdraw)
          ::cXml+= "<detExport>"                                                                                                 // Grupo de informações de exportação para o item
                 ::cXml+= ::XmlTag( "nDraw" , Left(::SoNumero(::cNdraw), 11))                                                    // O número do Ato Concessório de Suspensão deve ser preenchido com 11 dígitos (AAAANNNNNND) e o número do Ato Concessório de Drawback Isenção deve ser preenchido com 9 dígitos (AANNNNNND). (Observação incluída na NT 2013/005 v. 1.10)
          ::cXml+= "</detExport>"    

          ::cXml+= "<exportInd>"                                                                                                 // Grupo sobre exportação indireta
            ::cXml+= ::XmlTag( "nRE"     , Left(::SoNumero(::nNre), 12), 0)                                                      // Número do Registro de Exportação
            ::cXml+= ::XmlTag( "chNFe"   , Left(::cChnfe, 44))                                                                   // Chave de Acesso da NF-e recebida para exportação NF-e recebida com fim específico de exportação. No caso de operação com CFOP 3.503, informar a chave de acesso da NF-e que efetivou a exportação 
            ::cXml+= ::XmlTag( "qExport" , ::nQexport, 4)                                                                        // Quantidade do item realmente exportado A unidade de medida desta quantidade é a unidade de comercialização deste item. No caso de operação com CFOP 3.503, informar a quantidade de mercadoria devolvida
          ::cXml+= "</exportInd>"
       EndIf 
       // Next
   EndIf 
Return (Nil)

* -----------------> Metodo para gerar a tag de Exportação <------------------ *
METHOD fCria_ProdExporta()                                                                                                       // Colaboração Rubens Aluotto - 16/06/2025
   If !Empty(::cUfSaidapais) .and. Substr(::SoNumero(::cCfop), 1, 1) == [7]
      ::cXml+= "<exporta>"
             ::cXml+= ::XmlTag( "UFSaidaPais" , Left(::cUfSaidapais, 2))
             ::cXml+= ::XmlTag( "xLocExporta" , Left(::cXlocexporta, 60))
             ::cXml+= ::XmlTag( "xLocDespacho", Left(::cXlocdespacho, 60))
      ::cXml+= "</exporta>"
   EndIf 
Return (Nil)

* ------------> Metodo para gerar a tag do Responsável Técnico <-------------- *
METHOD fCria_Responsavel()
   If !Empty(::cRespNome) .and. !Empty(::cRespcnpj) .and. !Empty(::cRespemail)
      ::cXml+= "<infRespTec>" 
             ::cXml+= ::XmlTag( "CNPJ"     , Left(::SoNumeroCnpj(::cRespcnpj), 14))                                              // CNPJ do Responsável Técnico
             ::cXml+= ::XmlTag( "xContato" , Left(::cRespNome, 60))                                                              // Contato do Responsável Técnico
             ::cXml+= ::XmlTag( "email"    , Left(::cRespemail, 60))                                                             // E-mail do Responsável Técnico
             ::cXml+= ::XmlTag( "fone"     , Left(::Sonumero(::cRespfone), 14))                                                  // Telefone do Responsável Técnico
      ::cXml+= "</infRespTec>" 
   EndIf 
Return (Nil)

* -----------> Metodo para gerar a tag do Imposto de Importação <------------- *
METHOD fCria_ProdutoII()  // Marcelo Brigatti
   If Substr(Alltrim(::cCfOp), 1, 1) == [3]
      ::cXml+= "<II>"    // BLOCO P
            ::cXml  += ::XmlTag( "vBC"      , ::nVbci )
            ::cXml  += ::XmlTag( "vDespAdu" , ::nVdespadu )
            ::cXml  += ::XmlTag( "vII"      , ::nVii )
            ::cXml  += ::XmlTag( "vIOF"     , ::nViof )
            ::nVii_t+= ::nVii                                                                                                    // já acumula o valor dos produtosii para os totais
      ::cXml+= "</II>"
   EndIf 
Return (Nil)

* -----------> Metodo para Limpar Constantes de Imposto <--------------------- *                                                 // Jair Barreto
METHOD LimpaPropriedadesImposto()            
   ::cOrig       := ::cCsticms     := ::cModbc         := ::cModbcst     := []
   ::nVbc        := ::nPicms       := ::nVicms         := ::nPredbc      := 0
   ::nPmvast     := ::nPredbcst    := ::nVbcst         := ::nPicmst      := ::nVicmsst        := 0
   ::nPcredsn    := ::nVcredicmssn := 0
   ::cCstipi     := ::cCenq        := ::cCstipint      := []
   ::nVbcipi     := ::nPipi        := ::nVipi          := 0
   ::cCstPis     := ::cCstCofins   := ::cCstPisnt      := ::cCstCofinsnt := []
   ::nBcPis      := ::nAlPis       := ::nBcCofins      := ::nAlCofins    := 0
   ::nVbcufdest  := ::nPfcpufdest  := ::nPicmsufdest   := ::nPicmsinter  := ::nPicmsinterpart := 0
   ::nVfcpufdest := ::nVicmsufdest := ::nVicmsufremet  := 0
   // --- NOVO: Limpar propriedades da NT 2026.008 por item ---
   ::vUnComLiq   := ::vProdLiq     := ::vICMSPrevisto  := 0
   // --- INFO-11: Limpar variaveis ICMS monofasico por item ---
   ::nQbcmono     := ::nAdremicms     := ::nVicmsmono     := 0
   ::nQbcmonoreten:= ::nAdremicmsreten:= ::nVicmsmonoreten:= 0
Return (Nil)

* -----------------------> Metodo para fechar o XML <------------------------- *
METHOD fCria_Fechamento()
   If !Empty(::cAgropecuarioXml)
      ::cXml+= ::cAgropecuarioXml
   EndIf

   If !Empty(::cInfPaaXml)
      ::cXml+= ::cInfPaaXml
   EndIf

   ::cXml+= "</infNFe>"
   ::cXml+= "</NFe>"
Return (Nil)

* -----------------------> Metodo para Ler Certificado .PFX <----------------- *
METHOD fCertificadoNative()
   Local cDados:= SelecionarCertificadoNative()

   If Empty(cDados) .or. Left(cDados, 5) == [ERRO_]
      Return (Nil)
   Endif

   ::cCertNomecer:= ::cCertificado:= CertNativeToken(cDados, 1)
   ::cCertEmissor:= CertNativeToken(cDados, 2)
   ::dCertDataini:= StoD(CertNativeToken(cDados, 3))
   ::dCertDatafim:= StoD(CertNativeToken(cDados, 4))
   ::cCertImprDig:= CertNativeToken(cDados, 5)
   ::cCertSerial := CertNativeToken(cDados, 6)
   ::nCertVersao := Val(CertNativeToken(cDados, 7))
   ::lCertInstall:= CertNativeToken(cDados, 8) == [1]

   If Dtos(::dCertDatafim) < Dtos(Date())
      ::lCertVencido:= .T.
   Else
      ::lCertVencido:= .F.
   Endif

   If [CN=] $ ::cCertificado
      ::cCertificado:= Substr(::cCertificado, At([CN=], ::cCertificado) + 3)
      If [,] $ ::cCertificado
         ::cCertificado:= Substr(::cCertificado, 1, At([,], ::cCertificado) - 1)
      Endif
   Endif
Return (Nil)

* ---------> Metodo para ler dados do PFX sem CAPICOM e sem instalar <-------- *
METHOD fCertificadoPfx(cCertificadoArquivo, cCertificadoSenha) 
   Local cDados:= LerCertificadoPfxNative(cCertificadoArquivo, cCertificadoSenha)

   If Empty(cDados) .or. Left(cDados, 5) == [ERRO_]
      Return (Nil)
   Endif

   ::cCertNomecer:= ::cCertificado:= CertNativeToken(cDados, 1)
   ::cCertEmissor:= CertNativeToken(cDados, 2)
   ::dCertDataini:= StoD(CertNativeToken(cDados, 3))
   ::dCertDatafim:= StoD(CertNativeToken(cDados, 4))
   ::cCertImprDig:= CertNativeToken(cDados, 5)
   ::cCertSerial := CertNativeToken(cDados, 6)
   ::nCertVersao := Val(CertNativeToken(cDados, 7))
   ::lCertInstall:= CertNativeToken(cDados, 8) == [1]

   If Dtos(::dCertDatafim) < Dtos(Date())
      ::lCertVencido:= .T.
   Else
      ::lCertVencido:= .F.
   Endif

   If [CN=] $ ::cCertificado
      ::cCertificado:= Substr(::cCertificado, At([CN=], ::cCertificado) + 3)
      If [,] $ ::cCertificado
         ::cCertificado:= Substr(::cCertificado, 1, At([,], ::cCertificado) - 1)
      Endif
   Endif
Return (Nil)

* -------> Metodo para Buscar Certificado por Nome via CryptoAPI (sem CAPICOM) < *
METHOD fBuscaCertificado(cNomeCertificado, dValidFrom, dValidTo)
   Local cDados

   hb_Default(@cNomeCertificado, [])
   cNomeCertificado:= AllTrim(cNomeCertificado)
   dValidFrom      := CToD([])
   dValidTo        := CToD([])

   If Empty(cNomeCertificado)
      Return (.F.)
   Endif

   cDados:= BuscarCertificadoNative(cNomeCertificado)
   If Empty(cDados) .or. Left(cDados, 5) == [ERRO_]
      Return (.F.)
   Endif

   ::cCertNomecer:= ::cCertificado:= CertNativeToken(cDados, 1)
   ::cCertEmissor:= CertNativeToken(cDados, 2)
   ::dCertDataini:= StoD(CertNativeToken(cDados, 3))
   ::dCertDatafim:= StoD(CertNativeToken(cDados, 4))
   ::cCertImprDig:= CertNativeToken(cDados, 5)
   ::cCertSerial := CertNativeToken(cDados, 6)
   ::nCertVersao := Val(CertNativeToken(cDados, 7))
   ::lCertInstall:= CertNativeToken(cDados, 8) == [1]

   If Dtos(::dCertDatafim) < Dtos(Date())
      ::lCertVencido:= .T.
   Else
      ::lCertVencido:= .F.
   Endif

   If [CN=] $ ::cCertificado
      ::cCertificado:= Substr(::cCertificado, At([CN=], ::cCertificado) + 3)
      If [,] $ ::cCertificado
         ::cCertificado:= Substr(::cCertificado, 1, At([,], ::cCertificado) - 1)
      Endif
   Endif

   dValidFrom:= ::dCertDataini
   dValidTo  := ::dCertDatafim
Return (.T.)

* ----------------> Metodo para Assinar RPS SP via CryptoAPI <-------------- *
METHOD fAssinaRpsSp(cTexto, cSerial)
   hb_Default(@cSerial, ::cCertSerial)
   If Empty(cSerial)
      Return ([ERRO_ASSINATURA_RPS: serial do certificado nao informado.])
   Endif
   If Empty(cTexto)
      Return ([ERRO_ASSINATURA_RPS: texto para assinatura vazio.])
   Endif
Return (AssinarRpsSpNative(AllTrim(cSerial), cTexto))

* --------------------------> Metodo para Consultar Gtin <-------------------- *
METHOD fConsultaGTIN(cGtin)
   Local cSoap:= [], cRetorno:= [], cCStat:= [], cXMotivo:= [], cRet:= [], oServer:= Nil, lOk:= .F. 
   
   // Envelopamento SOAP 1.2
   cSoap:= [<?xml version="1.0" encoding="utf-8"?>] + ;
           [<soap12:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap12="http://www.w3.org/2003/05/soap-envelope">] + ;
             [<soap12:Body>] + ;
               [<ccgConsGTIN xmlns="http://www.portalfiscal.inf.br/nfe/wsdl/ccgConsGtin">] + ;
                 [<nfeDadosMsg xmlns="http://www.portalfiscal.inf.br/nfe/wsdl/ccgConsGtin">] + ;
                   [<consGTIN versao="1.00" xmlns="http://www.portalfiscal.inf.br/nfe">] + ;
                     [<GTIN>] + AllTrim(cGtin) + [</GTIN>] + ;
                   [</consGTIN>] + ;
                 [</nfeDadosMsg>] + ;
               [</ccgConsGTIN>] + ;
             [</soap12:Body>] + ;
           [</soap12:Envelope>]

   // Invoca o metodo comum de conexao (Passando POST e indicando que usa Certificado)
   cRetorno:= ::fEnviaRequisicao([POST], [https://dfe-servico.svrs.rs.gov.br/ws/ccgConsGTIN/ccgConsGTIN.asmx], cSoap, .T.)

   If Left(cRetorno, 5) == [ERRO|]
      Return (cRetorno)
   Endif

   hb_MemoWrit([retorno_gtin.xml], cRetorno)

   // Tratamento do Retorno usando ::ExtraiTag
   cCStat  := ::ExtraiTag(cRetorno, [cStat])
   cXMotivo:= ::ExtraiTag(cRetorno, [xMotivo])

   If cCStat == [9490] // GTIN localizado
      cRet:= [OK|] + cCStat + [|] + cXMotivo + [|] + ::ExtraiTag(cRetorno, [GTIN]) + [|] + ;
             ::ExtraiTag(cRetorno, [tpGTIN]) + [|] + ;
             ::ExtraiTag(cRetorno, [xProd]) + [|] + ;
             ::ExtraiTag(cRetorno, [NCM]) + [|] + ;
             ::ExtraiTagsRepetidas(cRetorno, [CEST])
   Else
      cRet:= [ERRO|] + cCStat + [ | ] + cXMotivo
   Endif
Return (cRet)

* ---------------------> Metodo para Extrair Valor de uma Tag <--------------- *
METHOD ExtraiTag(cXml, cTag)
   Local nIni:= At([<] + cTag + [>], cXml), nFim:= At([</] + cTag + [>], cXml)

   If nIni == 0
      Return ([])
   EndIf

   nIni+= Len(cTag) + 2
Return (SubStr(cXml, nIni, nFim - nIni))

* ---------------------> Metodo para extrair múltiplas ocorrências da mesma tag e retornar separadas por vírgula ou barra <--------------- *
METHOD ExtraiTagsRepetidas(cXml, cTag)
   Local cResult:= [], nIni:= 1, cBuscaOpen:= [<] + cTag + [>], cBuscaClose:= [</] + cTag + [>], nPosOpen, nPosClose

   Do While .T.
      nPosOpen:= Malc_At( cBuscaOpen, cXml, nIni )
      If nPosOpen == 0
         Exit
      Endif
      
      nPosOpen += Len(cBuscaOpen)
      nPosClose:= Malc_At( cBuscaClose, cXml, nPosOpen )
      
      If nPosClose > 0
         // Adiciona ao resultado com um separador se já houver conteúdo
         cResult+= iif(Empty(cResult), [], [|]) + SubStr(cXml, nPosOpen, nPosClose - nPosOpen)
         nIni   := nPosClose + Len(cBuscaClose)
      Else
         Exit
      Endif
   EndDo
Return (cResult)

* -------------------------> Metodo para Consultar Cnpj <--------------------- *
METHOD fConsultaCNPJ(cCnpj)
   Local oHttp, cRetorno, oErr, hResponse:= Malc_Hash(), nItem
   
   ::cCnpj_RazaoSocial:= ::cCnpj_NomeFantasia:= ::cCnpj_Situacao:= ::cCnpj_CnaePrincipal:= ::cCnpj_CnaeSecundario:= ::cCnpj_QSA:= []
   
   cCnpj:= ::SoNumero(cCnpj)
   
   If Len(cCnpj) # 14
      Return ([ERRO|CNPJ deve conter 14 dígitos])
   Endif

   cRetorno:= ::fEnviaRequisicao([GET], [https://www.receitaws.com.br/v1/cnpj/] + cCnpj)

   If Left(cRetorno, 5) == [ERRO|]
      Return (cRetorno)
   Endif

   hb_MemoWrit([retorno_cnpj.txt], cRetorno)  

   hb_jsonDecode(cRetorno, @hResponse)

   If ValType(hResponse) # [H]
      Return ([ERRO|O servidor retornou um formato inválido (não é JSON)])
   Endif

   If Malc_HHasKey(hResponse, [message])
      If [TOO MANY REQUESTS] $ Upper(hb_ValToStr(hResponse["message"]))
         Return ([ERRO|LIMITE EXCEDIDO: Aguarde 20 segundos para consultar novamente.])
      Endif
   Endif

   If Malc_HHasKey(hResponse, [status]) .and. hResponse["status"] == [ERROR]
      Return ([ERRO|ReceitaWS: ] + hb_UTF8ToStr(hb_defaultValue(hResponse["message"], [Erro desconhecido])))
   Endif

   ::cCnpj_Cnpj            := Alltrim(hb_defaultValue(hResponse["cnpj"], []))
   ::cCnpj_RazaoSocial     := Alltrim(hb_defaultValue(hResponse["nome"], []))
   ::cCnpj_NomeFantasia    := Alltrim(hb_defaultValue(hResponse["fantasia"], []))
   ::cCnpj_Situacao        := hb_defaultValue(hResponse["situacao"], [])
   ::cCnpj_Tipo            := hb_defaultValue(hResponse["tipo"], [])
   ::cCnpj_Abertura        := hb_defaultValue(hResponse["abertura"], [])
   ::cCnpj_Porte           := Alltrim(hb_defaultValue(hResponse["porte"], []))
   ::cCnpj_NaturezaJuridica:= Alltrim(hb_defaultValue(hResponse["natureza_juridica"], []))
   ::cCnpj_CapitalSocial   := hb_defaultValue(hResponse["capital_social"], [])
   
   // Endereço e Contato
   ::cCnpj_Logradouro      := Alltrim(hb_defaultValue(hResponse["logradouro"], []))
   ::cCnpj_Numero          := hb_defaultValue(hResponse["numero"], [])
   ::cCnpj_Complemento     := Alltrim(hb_defaultValue(hResponse["complemento"], []))
   ::cCnpj_Bairro          := Alltrim(hb_defaultValue(hResponse["bairro"], []))
   ::cCnpj_Municipio       := Alltrim(hb_defaultValue(hResponse["municipio"], []))
   ::cCnpj_UF              := hb_defaultValue(hResponse["uf"], [])
   ::cCnpj_CEP             := hb_defaultValue(hResponse["cep"], [])
   ::cCnpj_Email           := hb_defaultValue(hResponse["email"], [])
   ::cCnpj_Telefone        := hb_defaultValue(hResponse["telefone"], [])

   // Situação Detalhada
   ::cCnpj_EFR             := Alltrim(hb_defaultValue(hResponse["efr"], []))
   ::cCnpj_DataSituacao    := hb_defaultValue(hResponse["data_situacao"], [])
   ::cCnpj_MotivoSituacao  := Alltrim(hb_defaultValue(hResponse["motivo_situacao"], []))
   ::cCnpj_SitEspecial     := Alltrim(hb_defaultValue(hResponse["situacao_especial"], []))
   ::cCnpj_DataSitEspecial := hb_defaultValue(hResponse["data_situacao_especial"], [])

   // --- ATIVIDADE PRINCIPAL (Loop para garantir que pegamos todos se houver) ---
   If Malc_HHasKey(hResponse, [atividade_principal])
      For Each nItem In hResponse["atividade_principal"]
          ::cCnpj_CnaePrincipal+= nItem["code"] + [ - ] + Alltrim(nItem["text"]) + hb_eol()
      Next
   Endif

   // --- ATIVIDADES SECUNDÁRIAS ---
   If Malc_HHasKey(hResponse, [atividades_secundarias])
      For Each nItem In hResponse["atividades_secundarias"]
          ::cCnpj_CnaeSecundario+= nItem["code"] + [ - ] + Alltrim(nItem["text"]) + hb_eol()
      Next
   Endif

   // --- QSA (Quadro de Sócios e Administradores) ---
   If Malc_HHasKey(hResponse, [qsa]) .and. ValType(hResponse["qsa"]) == "A"
      For Each nItem In hResponse["qsa"]
          ::cCnpj_QSA+= Alltrim(nItem["nome"]) + " [" + Alltrim(nItem["qual"]) + "]" + hb_eol()
      Next
   Endif

   // --- DADOS DO SIMPLES / MEI ---
   ::lCnpj_OptanteSimples:= .F.
   If Malc_HHasKey(hResponse, [simples]) .and. ValType(hResponse["simples"]) == [H]
      ::lCnpj_OptanteSimples:= hb_defaultValue(hResponse["simples"]["optante"], .F.)
   Endif

   ::lCnpj_OptanteSimei:= .F.
   If Malc_HHasKey(hResponse, [simei]) .and. ValType(hResponse["simei"]) == [H]
      ::lCnpj_OptanteSimei:= hb_defaultValue(hResponse["simei"]["optante"], .F.)
   Endif
Return ([OK])

/*
 * Abre <NFeABI> e <infNFeABI>.
 * XSD: o namespace da ABI e .../nfeabi, NAO o .../nfe da NF-e. Namespace
 * errado derruba o documento na validacao de schema.
 * A <ds:Signature> nao e montada aqui - entra pela rotina de assinatura,
 * como irma de <infNFeABI> dentro de <NFeABI> (TNFeABI).
 */
METHOD fCria_XmlAbi()
   ::fCria_ChaveAcessoAbi()

   ::cXml+= '<NFeABI xmlns="http://www.portalfiscal.inf.br/nfeabi">'
   ::cXml+= '<infNFeABI versao="' + ::cAbiVersao + '" Id="NFeABI' + ::cId + '">'
Return (Nil)

/*
 * Chave de acesso de 44 posicoes.
 *
 * Composicao CONFIRMADA por dois pontos do schema:
 *   1) TChNFeABI  -> (UF)[0-9]{4}[A-Z0-9]{12}[0-9]{26} = 2+4+12+26 = 44
 *   2) o elemento <cNF> tem pattern [0-9]{7} - SETE digitos, nao seis
 *      como diz o Anexo I nem oito como na NF-e
 *
 * Com cNF de 7 as 44 posicoes so fecham incluindo o nSiteAutoriz:
 *    cUF(2) + AAMM(4) + CNPJ(14) + mod(2) + serie(3) + nNF(9) +
 *    tpEmis(1) + nSiteAutoriz(1) + cNF(7) + cDV(1) = 44
 *
 * Conferindo pelo outro lado: os 12 caracteres ALFANUMERICOS sao a base do
 * CNPJ novo, e os 26 numericos seguintes sao
 *    DVcnpj(2)+mod(2)+serie(3)+nNF(9)+tpEmis(1)+nSiteAutoriz(1)+cNF(7)+cDV(1)
 * que somam exatamente 26.
 *
 * O ::CalculaDigito() ja trata CNPJ alfanumerico: usa Asc(c) - 48, que e
 * exatamente o peso previsto para letras no modulo 11.
 */
METHOD fCria_ChaveAcessoAbi()
   Local dEmi:= Iif( Empty( ::dDataE ), Date(), ::dDataE ), cKey:= []

   cKey+= PadL( AllTrim( ::cUf ), 2, [0] )
   cKey+= SubStr( DToS( dEmi ), 3, 4 )                                        // AAMM da emissao
   cKey+= PadL( ::SoNumeroCnpj( ::cCnpj ), 14, [0] )
   cKey+= [77]                                                                // TModNFeABI = 77
   cKey+= PadL( AllTrim( ::cSerie ), 3, [0] )
   cKey+= PadL( AllTrim( ::cNf ), 9, [0] )
   cKey+= Iif( !( ::cTpemis $ [1_3_9] ), [1], Left( ::cTpemis, 1 ) )
   cKey+= Iif( Empty( ::cAbiNSiteAutoriz ), [0], Left( ::cAbiNSiteAutoriz, 1 ) )
   cKey+= PadL( AllTrim( ::cNrdoc ), 7, [0] )

   If Len( cKey ) # 43
      ::cId:= []
      Return ( ::cId )
   EndIf
Return ( ::cId:= cKey + ::CalculaDigito( cKey, [11] ) )

/* ==========================================================================
 *  ide  /  NFref
 * ========================================================================== 
 * Grupo <ide>.
 * XSD: a sequencia inclui <tpNF> entre dhEmi e tpImp, campo que o Anexo I
 * nao lista e que e obrigatorio.
 */
METHOD fCria_IdeAbi()
   ::cXml+= [<ide>]
      ::cXml+= ::XmlTag( [cUF]   , PadL( AllTrim( ::cUf ), 2, [0] ) )
      ::cXml+= ::XmlTag( [cNF]   , PadL( AllTrim( ::cNrdoc ), 7, [0] ) )   // XSD: pattern [0-9]{7}
      ::cXml+= ::XmlTag( [mod]   , [77] )
      ::cXml+= ::XmlTag( [serie] , AllTrim( ::cSerie ) )
      ::cXml+= ::XmlTag( [nNF]   , AllTrim( ::cNf ) )
      ::cXml+= ::XmlTag( [dhEmi] , ::DateTimeXml( ::dDataE, ::cTimeE ) )
      ::cXml+= ::XmlTag( [tpNF]  , Iif( !( ::cTpNf $ [0_1] ), [0], Left( ::cTpNf, 1 ) ) )
      ::cXml+= ::XmlTag( [tpImp] , Iif( !( ::cTpimp $ [0_1_2] ), [1], Left( ::cTpimp, 1 ) ) )

      ::cXml+= [<gModNat>]
         ::cXml+= ::XmlTag( [modOper], Iif( !( ::cAbiModOper $ [01_02_03_04] ), [01], PadL( AllTrim( ::cAbiModOper ), 2, [0] ) ) )
         ::cXml+= ::XmlTag( [natOper], Iif( !( ::cAbiNatOper $ [01_02_03_04_05_06_07_08_09_10_11_12_13_14_15] ), [01], PadL( AllTrim( ::cAbiNatOper ), 2, [0] ) ) )

         If !Empty( ::cAbiDetOper )
            ::cXml+= ::XmlTag( [detOper], Iif( !( ::cAbiDetOper $ [01_02_03_04_05_06_07_08_09_10_11_12_13_14_15_16_17_18_19_20_21_22_23_24_25_26_27_28_29_30_31_32_33_34] ), [01], PadL( AllTrim( ::cAbiDetOper ), 2, [0] ) ) )
         EndIf
      ::cXml+= [</gModNat>]

      ::cXml+= ::XmlTag( [tpEmis]      , Iif( !( ::cTpemis $ [1_9] ), [1], Left( ::cTpemis, 1 ) ) )
      ::cXml+= ::XmlTag( [nSiteAutoriz], Iif( Empty( ::cAbiNSiteAutoriz ), [0], Left( ::cAbiNSiteAutoriz, 1 ) ) )
      ::cXml+= ::XmlTag( [cDV]         , Right( ::cId, 1 ) )
      ::cXml+= ::XmlTag( [tpAmb]       , Iif( !( ::cAmbiente $ [1_2] ), [2], Left( ::cAmbiente, 1 ) ) )
      ::cXml+= ::XmlTag( [finNFe]      , Iif( !( ::cFinnfe $ [1_2] ), [1], Left( ::cFinnfe, 1 ) ) )
      ::cXml+= ::XmlTag( [procEmi]     , Iif( !( ::cProcemi $ [0_1] ), [0], Left( ::cProcemi, 1 ) ) )
      ::cXml+= ::XmlTag( [verProc]     , Left( ::cVerProc, 20 ) )

      If ::cTpemis == [9]
         ::cXml+= [<gCont>]
            ::cXml+= ::XmlTag( [dhCont], ::DateTimeXml( ::dDhcont, ::cTimeE ) )
            ::cXml+= ::XmlTag( [xJust] , Left( ::cXjust, 256 ) )
         ::cXml+= [</gCont>]
      EndIf
   ::cXml+= [</ide>]
Return (Nil)

/*
 * Grupo <NFref> (0-500).
 * XSD: e IRMAO de <ide>, dentro de infNFeABI. O Anexo I coloca BA01 com
 * Pai = B01 (ide), o que nao valida contra o schema.
 * Chamar logo depois de fCria_IdeAbi().
 */
METHOD fCria_NFrefAbi()
   Local i, cRef, aVistos:= {}

   For i:= 1 To Min( Len( ::aAbiNFref ), 500 )
       cRef:= ::SoNumero( ::aAbiNFref[ i ] )
       If Len( cRef ) == 44 .and. cRef # ::cId .and. ;
          AScan( aVistos, { | e | e == cRef } ) == 0
          AAdd( aVistos, cRef )
          ::cXml+= [<NFref>]
             ::cXml+= ::XmlTag( [refNFeABI], cRef )
          ::cXml+= [</NFref>]
       EndIf
   Next
Return (Nil)

/*==========================================================================
 *  emit
 * ========================================================================== 
 * Grupo <emit>.
 * XSD: a sequencia e CNPJ|CPF, xNome, xFant, enderEmit, tpEmit.
 * NAO existe <tpIMF> - o campo C19 do Anexo I nao tem contrapartida no
 * schema e provocaria falha de validacao se fosse gravado.
 */
METHOD fCria_EmitenteAbi()
   Local cDoc:= ::SoNumeroCnpj( ::cCnpj ), cNome:= ::cXnomee

   If ::cAmbiente == [2]
      cNome:= [NF-E ABI EMITIDA EM AMBIENTE DE HOMOLOGACAO - SEM VALOR FISCAL]
   EndIf

   ::cXml+= [<emit>]
      If Len( cDoc ) == 11
         ::cXml+= ::XmlTag( [CPF] , cDoc )
      Else
         ::cXml+= ::XmlTag( [CNPJ], PadL( cDoc, 14, [0] ) )
      EndIf

      ::cXml+= ::XmlTag( [xNome], Left( cNome, Iif( ::cAmbiente == [2], 82, 60 ) ) )

      If !Empty( ::cXfant )
         ::cXml+= ::XmlTag( [xFant], Left( ::cXfant, 60 ) )
      EndIf

      ::fCria_EnderecoAbiAux( [enderEmit], ::aAbiEnderEmit )

      ::cXml+= ::XmlTag( [tpEmit], Iif( !( AllTrim( ::cAbiTpEmit ) $ [01_02_03_04_05_06_07_08_09_10_99] ), [01], PadL( AllTrim( ::cAbiTpEmit ), 2, [0] ) ) )
   ::cXml+= [</emit>]
Return (Nil)

/* ==========================================================================
 *  transmit / adquirente / endereco
 * ==========================================================================
 * Acumula um transmitente. Chamar de 1 a 99 vezes.
 *   aEnder = { xLgr, nro, xCpl, xBairro, cMun, xMun, UF, CEP, cPais, xPais, fone }
 * O endereco do transmitente e opcional no schema (0-1); informe quando o
 * transmitente for o declarante.
 */
METHOD AddTransmitenteAbi( cDoc, cNome, nProp, cIndDecl, cIndContrib, aEnder )
   hb_Default( @cIndDecl   , [0] )
   hb_Default( @cIndContrib, [0] )
   hb_Default( @nProp      , 0 )
   hb_Default( @aEnder     , {} )

   AAdd( ::aAbiTransmit, { ::SoNumeroCnpj( cDoc ), cNome, nProp, cIndDecl, cIndContrib, aEnder } )
Return ( Len( ::aAbiTransmit ) )

/*
 * Grupo <transmit> (1-99), atributo nTransmit sequencial.
 * O declarante e movido para nTransmit = 1, exigencia da regra E02 do
 * Anexo I. Na modalidade 02 o indDeclarante fica com o adquirente.
 */
METHOD fCria_TransmitentesAbi()
   Local i, nPos, aItem, lArremat:= ( AllTrim( ::cAbiModOper ) == [02] )

   If !lArremat
      nPos:= AScan( ::aAbiTransmit, { | e | e[ 4 ] == [1] } )
      If nPos > 1
         aItem:= ::aAbiTransmit[ nPos ]
         ADel( ::aAbiTransmit, nPos )
         ASize( ::aAbiTransmit, Len( ::aAbiTransmit ) - 1 )
         AIns( ::aAbiTransmit, 1 )
         ::aAbiTransmit[ 1 ]:= aItem
      EndIf
   EndIf

   For i:= 1 To Len( ::aAbiTransmit )
       aItem:= ::aAbiTransmit[ i ]

       ::cXml+= [<transmit nTransmit="] + hb_NtoS( i ) + [">]

          If !lArremat
             ::cXml+= ::XmlTag( [indDeclarante], Iif( !aItem[ 4 ] $ [0_1], [0], Left( aItem[ 4 ], 1 ) ) )  
          EndIf

          If Len( aItem[ 1 ] ) == 11
             ::cXml+= ::XmlTag( [CPF] , aItem[ 1 ] )
          Else
             ::cXml+= ::XmlTag( [CNPJ], PadL( aItem[ 1 ], 14, [0] ) )
          EndIf

          ::cXml+= ::XmlTag( [xNome], Left( Iif( ::cAmbiente == [2], [NF-E ABI EMITIDA EM AMBIENTE DE HOMOLOGACAO - SEM VALOR FISCAL], aItem[ 2 ] ), 62 ) )

          If ValType( aItem[ 6 ] ) == [A] .and. Len( aItem[ 6 ] ) >= 7
             ::fCria_EnderecoAbiAux( [enderTransmit], aItem[ 6 ] )
          EndIf

          If aItem[ 3 ] > 0
             ::cXml+= ::XmlTag( [pTransIndiv], aItem[ 3 ], 4 )
          EndIf

          If !Empty( aItem[ 5 ] )
             ::cXml+= ::XmlTag( [indContrib], Iif( !aItem[ 5 ] $ [0_1_2], [0], Left( aItem[ 5 ], 1 ) ) )      
          EndIf

       ::cXml+= [</transmit>]
   Next
Return (Nil)

METHOD AddAdquirenteAbi( cDoc, cNome, nPerc, cIndDecl, cIndContrib, aEnder )
   hb_Default( @cIndDecl   , [0] )
   hb_Default( @cIndContrib, [0] )
   hb_Default( @nPerc      , 0 )
   hb_Default( @aEnder     , {} )

   AAdd( ::aAbiAdquirente, { ::SoNumeroCnpj( cDoc ), cNome, nPerc, cIndDecl, cIndContrib, aEnder } )
Return ( Len( ::aAbiAdquirente ) )

/*
 * Grupo <adquirente> (1-99), atributo nAdquir sequencial.
 * XSD: o endereco e OBRIGATORIO (1-1) e NAO existe <gCredIndiv> - os campos
 * F20/F21/F22 do Anexo I nao tem contrapartida no schema, entao o credito
 * individual de IBS/CBS nao entra no XML.
 */
METHOD fCria_AdquirentesAbi()
   Local i, aItem, lArremat:= ( AllTrim( ::cAbiModOper ) == [02] )

   For i:= 1 To Len( ::aAbiAdquirente )
       aItem:= ::aAbiAdquirente[ i ]

       ::cXml+= [<adquirente nAdquir="] + hb_NtoS( i ) + [">]

          If lArremat
             ::cXml+= ::XmlTag( [indDeclarante], Iif( !aItem[ 4 ] $ [0_1], [0], Left( aItem[ 4 ], 1 ) ) ) 
          EndIf

          If Len( aItem[ 1 ] ) == 11
             ::cXml+= ::XmlTag( [CPF] , aItem[ 1 ] )
          Else
             ::cXml+= ::XmlTag( [CNPJ], PadL( aItem[ 1 ], 14, [0] ) )
          EndIf

          ::cXml+= ::XmlTag( [xNome], Left( Iif( ::cAmbiente == [2], [NF-E ABI EMITIDA EM AMBIENTE DE HOMOLOGACAO - SEM VALOR FISCAL], aItem[ 2 ] ), 62 ) )

          ::fCria_EnderecoAbiAux( [enderAdquirente], aItem[ 6 ] )

          If aItem[ 3 ] > 0 .and. ::cTpNf == [0] .and. ::cAbiModOper == [02]
             ::cXml+= ::XmlTag( [pAquisicao], aItem[ 3 ], 4 )
          EndIf

          If !Empty( aItem[ 5 ] )
             ::cXml+= ::XmlTag( [indContrib], Iif( !aItem[ 5 ] $ [0_1_2], [0], Left( aItem[ 5 ], 1 ) ) )      
          EndIf

       ::cXml+= [</adquirente>]
   Next
Return (Nil)

/*
 * TEndereco do schema, usado por enderEmit, enderTransmit, enderAdquirente
 * e enderImovel. Recebe o nome da tag porque so muda o rotulo.
 *   aEnder = { xLgr, nro, xCpl, xBairro, cMun, xMun, UF, CEP, cPais, xPais, fone }
 */
METHOD fCria_EnderecoAbiAux( cTag, aEnder )
   If ValType( aEnder ) # [A] .or. Len( aEnder ) < 7
      Return (Nil)
   EndIf

   ::cXml+= [<] + cTag + [>]
      ::cXml+= ::XmlTag( [xLgr], Left( aEnder[ 1 ], 60 ) )
      ::cXml+= ::XmlTag( [nro] , Left( aEnder[ 2 ], 60 ) )

      If !Empty( aEnder[ 3 ] )
         ::cXml+= ::XmlTag( [xCpl], Left( aEnder[ 3 ], 60 ) )
      EndIf
      If !Empty( aEnder[ 4 ] )
         ::cXml+= ::XmlTag( [xBairro], Left( aEnder[ 4 ], 60 ) )
      EndIf

      ::cXml+= ::XmlTag( [cMun], Left( ::SoNumero( aEnder[ 5 ] ), 7 ) )
      ::cXml+= ::XmlTag( [xMun], Left( aEnder[ 6 ], 60 ) )
      ::cXml+= ::XmlTag( [UF]  , Left( Upper( aEnder[ 7 ] ), 2 ) )

      If Len( aEnder ) >= 8 .and. !Empty( aEnder[ 8 ] )
         ::cXml+= ::XmlTag( [CEP], PadL( ::SoNumero( aEnder[ 8 ] ), 8, [0] ) )
      EndIf
      If Len( aEnder ) >= 10 .and. !Empty( aEnder[ 9 ] )
         ::cXml+= ::XmlTag( [cPais], Left( ::SoNumero( aEnder[ 9 ] ), 4 ) )
         ::cXml+= ::XmlTag( [xPais], Left( aEnder[ 10 ], 60 ) )
      EndIf
      If Len( aEnder ) >= 11 .and. !Empty( aEnder[ 11 ] )
         ::cXml+= ::XmlTag( [fone], Left( ::SoNumero( aEnder[ 11 ] ), 14 ) )
      EndIf
   ::cXml+= [</] + cTag + [>]
Return (Nil)

/* ==========================================================================
 *  autXML / imovel
 * ========================================================================== */
METHOD AddAutXmlAbi( cDoc )
   If Len( ::aAbiAutXml ) < 10
      AAdd( ::aAbiAutXml, ::SoNumeroCnpj( cDoc ) )
   EndIf
Return ( Len( ::aAbiAutXml ) )

/* XSD: TAutXML tem atributo nAutXML obrigatorio. */
METHOD fCria_AutXmlAbi()
   Local i

   For i:= 1 To Len( ::aAbiAutXml )
       ::cXml+= [<autXML nAutXML="] + hb_NtoS( i ) + [">]
          If Len( ::SoNumeroCnpj( ::aAbiAutXml[ i ] ) ) == 11
             ::cXml+= ::XmlTag( [CPF] , Left( ::SoNumero( ::aAbiAutXml[ i ] ), 11) )
          Else
             ::cXml+= ::XmlTag( [CNPJ], Left( ::SoNumeroCnpj( ::aAbiAutXml[ i ] ), 14) )
          EndIf
       ::cXml+= [</autXML>]
   Next
Return (Nil)

/*
 * Acumula um imovel adicional para o grupo <gTorna>.
 * XSD: imovelTorna e 1-30, nao 1-1 como no Anexo I.
 *   aImovel = { tipo, cCIB, indIPTU, nIptu, indIncra, nIncra, espImovel,
 *               xOutrosEspecies, enquadramento, aEnder, obsLocalImovel,
 *               areaTotal, uAreaTotal, cartorioRegistro, matricTransc }
 */
METHOD AddImovelTornaAbi( aImovel )
   If Len( ::aAbiImovelTorna ) < 30
      AAdd( ::aAbiImovelTorna, aImovel )
   EndIf
Return ( Len( ::aAbiImovelTorna ) )

/*
 * TImovel do schema. Serve para <imovel> e para <imovelTorna>.
 * Sem o segundo parametro usa as propriedades ::cAbiImov*; com array usa os
 * valores dele, o que permite montar os imoveis da torna.
 * XSD: <cadastro> e OPCIONAL (0-1) e <enquadramento> tem 2 digitos.
 */
METHOD fCria_ImovelAbi( cTagGrupo, aImovel )
   Local aI

   hb_Default( @cTagGrupo, [imovel] )

   If ValType( aImovel ) == [A] .and. Len( aImovel ) >= 15
      aI:= aImovel
   Else
      aI:= { ::cAbiImovTipo, ::cAbiImovCib, ::cAbiImovIndIptu, ::cAbiImovNIptu, ;
             ::cAbiImovIndIncra, ::cAbiImovNIncra, ::cAbiImovEspecie, ;
             ::cAbiImovXOutrasEsp, ::cAbiImovEnquadr, ::aAbiEnderImovel, ;
             ::cAbiImovObsLocal, ::nAbiImovAreaTotal, ::cAbiImovUArea, ;
             ::cAbiImovCartorio, ::cAbiImovMatricula }
   EndIf

   ::cXml+= [<] + cTagGrupo + [>]
      ::cXml+= ::XmlTag( [tipo], Iif( !( aI[ 1 ] $ [1_2] ), [1], Left( aI[ 1 ], 1 ) ) )

      If !Empty( aI[ 2 ] ) .or. !Empty( aI[ 3 ] ) .or. !Empty( aI[ 5 ] )
         ::cXml+= [<cadastro>]
            If !Empty( aI[ 2 ] )
               ::cXml+= ::XmlTag( [cCIB], Left( aI[ 2 ], 60 ) )
            EndIf
            If !Empty( aI[ 3 ] )
               ::cXml+= ::XmlTag( [indIPTU], Iif( !( aI[ 3 ] $ [0_1] ), [1], Left( aI[ 3 ], 1 ) ) )

               If aI[ 3 ] == [1]
                  ::cXml+= ::XmlTag( If( ::lAbiNomesNT2026, [nIPTU], [nIptu] ), Left( aI[ 4 ], 60 ) )
               EndIf
            EndIf
            If !Empty( aI[ 5 ] )
               ::cXml+= ::XmlTag( If( ::lAbiNomesNT2026, [indINCRA], [indIncra] ), Iif( !( aI[ 5 ] $ [0_1] ), [1], Left( aI[ 5 ], 1 ) ) )

               If aI[ 5 ] == [1]
                  ::cXml+= ::XmlTag( If( ::lAbiNomesNT2026, [nINCRA], [nIncra] ), Left( aI[ 6 ], 60 ) )
               EndIf
            EndIf
         ::cXml+= [</cadastro>]
      EndIf

      ::cXml+= ::XmlTag( [espImovel], Iif( !( AllTrim( aI[ 7 ] ) $ [01_02_03_04_05_06_07_08_09_10_11_12_99] ), [01], PadL( AllTrim( aI[ 7 ] ), 2, [0] ) ) )

      If AllTrim( aI[ 7 ] ) == [99]
         ::cXml+= ::XmlTag( [xOutrosEspecies], Left( aI[ 8 ], 60 ) )
      EndIf
      If !Empty( aI[ 9 ] )
         ::cXml+= ::XmlTag( [enquadramento], Iif( !( AllTrim( aI[ 9 ] ) $ [01_02_03_04] ), [01], PadL( AllTrim( aI[ 9 ] ), 2, [0] ) ) )
      EndIf

      ::fCria_EnderecoAbiAux( [enderImovel], aI[ 10 ] )

      If !Empty( aI[ 11 ] )
         ::cXml+= ::XmlTag( [obsLocalImovel], Left( aI[ 11 ], 200 ) )
      EndIf
      If aI[ 12 ] > 0
         ::cXml+= ::XmlTag( [areaTotal] , aI[ 12 ], 2 )
         ::cXml+= ::XmlTag( [uAreaTotal], Iif( !( aI[ 13 ] $ [m2_ha] ), [m2], aI[ 13 ] ) )
      EndIf
      If !Empty( aI[ 14 ] )
         ::cXml+= ::XmlTag( [cartorioRegistro], Left( aI[ 14 ], 60 ) )
      EndIf
      If !Empty( aI[ 15 ] )
         ::cXml+= ::XmlTag( [matricTransc], Left( aI[ 15 ], 60 ) )
      EndIf
   ::cXml+= [</] + cTagGrupo + [>]
Return (Nil)

/* ==========================================================================
 *  infOper
 * ========================================================================== */
METHOD AddCorretagemAbi( cDoc, cNome, nValor )
   hb_Default( @nValor, 0 )
   AAdd( ::aAbiCorretagem, { ::SoNumeroCnpj( cDoc ), cNome, nValor } )
Return ( Len( ::aAbiCorretagem ) )

/*
 * Grupo <infOper>.
 *
 * XSD - ordem obrigatoria da sequencia, diferente do Anexo I:
 *   pTransImovel, vTotalOperacao, indTorna, gTorna, gIncorpLote,
 *   gRedAjusteImovel, indRedSocial, vRedSocial, instrumento,
 *   indIntermedCorret, gIntermedCorret
 *
 * Outras diferencas:
 *   - gIncorpLote e 0-1 (nao 0-99) e tem <cCIBObra>
 *   - gRedAjusteImovel tem <vContrap>, nao vOutorgaOnerosa + vDemaisContrap
 *   - existe <vRedSocial> no nivel do imovel, alem do vRedSocialIndiv
 */
METHOD fCria_OperacaoAbi()
   Local i, aItem, cMod:= PadL( AllTrim( ::cAbiModOper ), 2, [0] ), lTorna:= ( ::cAbiIndTorna == [1] )

   ::cXml+= [<infOper>]

      If ::nAbiPTransImovel > 0
         ::cXml+= ::XmlTag( [pTransImovel], ::nAbiPTransImovel, 4 )
      EndIf
      ::cXml+= ::XmlTag( [vTotalOperacao], ::nAbiVTotalOperacao, 2 )

      If !Empty( ::cAbiIndTorna )
         ::cXml+= ::XmlTag( [indTorna], Iif( !::cAbiIndTorna $ [0_1], [0], Left( ::cAbiIndTorna, 1 ) ) )
      EndIf

      If lTorna
         ::cXml+= [<gTorna>]
            ::cXml+= ::XmlTag( [vTorna], ::nAbiVTorna, 2 )
            For i:= 1 To Min( Len( ::aAbiImovelTorna ), 30 )
                ::fCria_ImovelAbi( [imovelTorna], ::aAbiImovelTorna[ i ] )
            Next
         ::cXml+= [</gTorna>]
      EndIf

      // XSD: gIncorpLote vem ANTES do gRedAjusteImovel
      If !Empty( ::cAbiIndIncorpLote )
         ::cXml+= [<gIncorpLote>]
            ::cXml+= ::XmlTag( [indIncorpLote], Iif( !::cAbiIndIncorpLote $ [0_1], [0], Left( ::cAbiIndIncorpLote, 1 ) ) )

            If ::cAbiIndIncorpLote == [1]
               If !Empty( ::cAbiCnpjEmpImob )
                  ::cXml+= ::XmlTag( [CNPJempImob], PadL( ::SoNumeroCnpj( ::cAbiCnpjEmpImob ), 14, [0] ) )
               EndIf
               If !Empty( ::cAbiCibObra )
                  ::cXml+= ::XmlTag( [cCIBObra], Left( ::cAbiCibObra, 60 ) )
               EndIf
            EndIf
         ::cXml+= [</gIncorpLote>]
      EndIf

      If ::lAbiRedAjuste .and. cMod # [03] .and. !lTorna
         ::cXml+= [<gRedAjusteImovel>]
            If ::nAbiVInicial > 0
               ::cXml+= ::XmlTag( [vInicial], ::nAbiVInicial, 2 )
            EndIf
            If ::nAbiVItbi > 0
               ::cXml+= ::XmlTag( [vITBI], ::nAbiVItbi, 2 )
            EndIf
            If ::nAbiVLaudemio > 0
               ::cXml+= ::XmlTag( [vLaudemio], ::nAbiVLaudemio, 2 )
            EndIf
            If ::nAbiVContrap > 0
               ::cXml+= ::XmlTag( [vContrap], ::nAbiVContrap, 2 )
            EndIf
            ::cXml+= ::XmlTag( [vRedAjusteImovel], ::nAbiVRedAjusteImovel, 2 )
         ::cXml+= [</gRedAjusteImovel>]
      EndIf

      If !Empty( ::cAbiIndRedSocial ) .and. cMod # [03] .and. !lTorna .and. !( PadL( AllTrim( ::cAbiImovEnquadr ), 2, [0] ) $ [02_04] )
         ::cXml+= ::XmlTag( [indRedSocial], Iif( !::cAbiIndRedSocial $ [0_1], [0], Left( ::cAbiIndRedSocial, 1 ) ) )
         If ::cAbiIndRedSocial == [1] .and. ::nAbiVRedSocial > 0
            ::cXml+= ::XmlTag( [vRedSocial], ::nAbiVRedSocial, 2 )
         EndIf
      EndIf

      ::cXml+= [<instrumento>]
         ::cXml+= ::XmlTag( [tpInstrumento], Iif( !::cAbiTpInstrumento $ [01_02_03_04_05_06_07_08_09_10_11_99], [01], PadL( ::cAbiTpInstrumento, 2, [0] ) ) )

         If AllTrim( ::cAbiTpInstrumento ) == [99]
            ::cXml+= ::XmlTag( [xOutrosInst], Left( ::cAbiXOutrosInst, 60 ) )
         EndIf
         ::cXml+= ::XmlTag( [dtInstrumento], ::DateXml( ::dAbiDtInstrumento ) )
      ::cXml+= [</instrumento>]

      If !Empty( ::cAbiIndIntermed )
         ::cXml+= ::XmlTag( [indIntermedCorret], Iif( !::cAbiIndIntermed $ [0_1], [0], Left( ::cAbiIndIntermed, 1 ) ) )

         If ::cAbiIndIntermed == [1]
            For i:= 1 To Min( Len( ::aAbiCorretagem ), 99 )
                aItem:= ::aAbiCorretagem[ i ]
                ::cXml+= [<gIntermedCorret nCorretagem="] + hb_NtoS( i ) + [">]
                   If Len( aItem[ 1 ] ) == 11
                      ::cXml+= ::XmlTag( [CPF] , aItem[ 1 ] )
                   Else
                      ::cXml+= ::XmlTag( [CNPJ], PadL( aItem[ 1 ], 14, [0] ) )
                   EndIf
                   ::cXml+= ::XmlTag( [xNome]      , Left( aItem[ 2 ], 60 ) )
                   ::cXml+= ::XmlTag( [vCorretagem], aItem[ 3 ], 2 )
                ::cXml+= [</gIntermedCorret>]
            Next
         EndIf
      EndIf
   ::cXml+= [</infOper>]
Return (Nil)

/* ==========================================================================
 *  gInfTrib
 * ==========================================================================
   gIBSUF, gIBSMun e gCBS tem a mesma forma: aliquota, gRed, valor. */
METHOD fCria_GrupoAliqAbi( cTag, cTagAliq, nAliq, nRed, cTagValor, nValor )

   hb_Default( @nAliq , 0 )
   hb_Default( @nRed  , 0 )
   hb_Default( @nValor, 0 )

   ::cXml+= [<] + cTag + [>]
      ::cXml+= ::XmlTag( cTagAliq, nAliq, 4 )

      ::cXml+= [<gRed>]
         ::cXml+= ::XmlTag( [pRedAliq] , nRed, 4 )
         ::cXml+= ::XmlTag( [pAliqEfet], ( nAliq / 100 ) * ( 1 - ( nRed / 100 ) ), 4 )
      ::cXml+= [</gRed>]

      ::cXml+= ::XmlTag( cTagValor, nValor, 2 )
   ::cXml+= [</] + cTag + [>]
Return (Nil)


/*
 * Grupo <gInfTrib>.
 * XSD: gCompraGov, depois IBSCBS { CST, cClassTrib, gIBSCBS, gEstornoCred }.
 * Dentro de gIBSCBS: vOperacIndiv, vTornaIndiv, vRedAjusteIndiv,
 * vRedSocialIndiv, vBC, gIBSUF, gIBSMun, gCBS, gTribCompraGov.
 */
METHOD fCria_TributacaoAbi()
   Local cMod  := PadL( AllTrim( ::cAbiModOper ), 2, [0] ), lTorna:= ( ::cAbiIndTorna == [1] )

   ::cXml+= [<gInfTrib>]

      If !Empty( ::cAbiTpEnteGov )
         ::cXml+= [<gCompraGov>]
            ::cXml+= ::XmlTag( [tpEnteGov], Iif( !::cAbiTpEnteGov $ [1_2_3_4], [1], Left( ::cAbiTpEnteGov, 1 ) ) )                            // Left( ::cAbiTpEnteGov, 1 ) )
            ::cXml+= ::XmlTag( [pRedutor] , ::nAbiPRedutorGov, 4 )
            ::cXml+= ::XmlTag( [tpOperGov], Iif( !::cAbiTpOperGov $ [1_2], [1], Left( ::cAbiTpOperGov, 1 ) ) )
         ::cXml+= [</gCompraGov>]
      EndIf

      ::cXml+= [<IBSCBS>]
         ::cXml+= ::XmlTag( "CST"       , Left(::cCclasstrib, 3))
         ::cXml+= ::XmlTag( "cClassTrib", Left(::cCclasstrib, 6))

         If ::lAbiGIbsCbs
            ::cXml+= [<gIBSCBS>]
               ::cXml+= ::XmlTag( [vOperacIndiv], ::nAbiVOperacIndiv, 2 )

               If lTorna
                  ::cXml+= ::XmlTag( [vTornaIndiv], ::nAbiVTornaIndiv, 2 )
               EndIf
               If cMod # [03] .and. !lTorna
                  ::cXml+= ::XmlTag( [vRedAjusteIndiv], ::nAbiVRedAjusteIndiv, 2 )
               EndIf
               If ::cAbiIndRedSocial == [1] .and. cMod # [03] .and. !lTorna
                  ::cXml+= ::XmlTag( [vRedSocialIndiv], ::nAbiVRedSocialIndiv, 2 )
               EndIf

               ::cXml+= ::XmlTag( [vBC], ::nVbcibs )

               ::fCria_GrupoAliqAbi( [gIBSUF] , [pIBSUF] , ::nAbiPIbsUf , ::nAbiPRedAliqUf , [vIBSUF] , ::nAbiVIbsUf  )
               ::fCria_GrupoAliqAbi( [gIBSMun], [pIBSMun], ::nPibsmun, ::nAbiPRedAliqMun, [vIBSMun], ::nAbiVIbsMun )
               ::fCria_GrupoAliqAbi( [gCBS]   , [pCBS]   , ::nAbiPCbs   , ::nAbiPRedAliqCbs, [vCBS]   , ::nAbiVCbs    )

               If !Empty( ::cAbiTpEnteGov )
                  ::cXml+= [<gTribCompraGov>]
                     ::cXml+= ::XmlTag( [pAliqIBSUF] , ::nAbiPIbsUf, 4 )
                     ::cXml+= ::XmlTag( [vTribIBSUF] , Round( ::nVbcibs * ( ::nAbiPIbsUf / 100 ), 2 ) )
                     ::cXml+= ::XmlTag( [pAliqIBSMun], ::nPibsmun, 4 )
                     ::cXml+= ::XmlTag( [vTribIBSMun], Round( ::nVbcibs * ( ::nPibsmun / 100 ), 2 ) )
                     ::cXml+= ::XmlTag( [pAliqCBS]   , ::nAbiPCbs, 4 )
                     ::cXml+= ::XmlTag( [vTribCBS]   , Round( ::nVbcibs * ( ::nAbiPCbs / 100 ), 2 ) )
                  ::cXml+= [</gTribCompraGov>]
               EndIf
            ::cXml+= [</gIBSCBS>]
         EndIf

         If ::lAbiEstornoCred
            ::cXml+= [<gEstornoCred>]
               ::cXml+= ::XmlTag( [vIBSEstCred], ::nAbiVIbsEstCred, 2 )
               ::cXml+= ::XmlTag( [vCBSEstCred], ::nAbiVCbsEstCred, 2 )
            ::cXml+= [</gEstornoCred>]
         EndIf
      ::cXml+= [</IBSCBS>]
   ::cXml+= [</gInfTrib>]
Return (Nil)

/* ==========================================================================
 *  pag - ATENCAO: nada a ver com o grupo Y do Anexo I
 * ==========================================================================
 * XSD: <pag> tem dois grupos, os dois 0-99:
 *
 *   detPagImovel     { tPag(2), xPag(opc), vPag }                 @nDetPag
 *   detPagIncorpLote { tParcela(16), nParcela(1-3), xParcela }    @nDetPag
 *
 * Nao existem meioPag, periodParcelas, nParcelas, dtPag nem dtVenc - todos
 * os campos Y03 a Y09 do Anexo I foram substituidos por esta estrutura.
 */
METHOD AddPagImovelAbi( cTPag, nValor, cDesc )
   hb_Default( @nValor, 0 )
   hb_Default( @cDesc , [] )
   AAdd( ::aAbiPagImovel, { PadL( AllTrim( cTPag ), 2, [0] ), nValor, cDesc } )
Return ( Len( ::aAbiPagImovel ) )

METHOD AddPagIncorpLoteAbi( cTParcela, nParcela, cXParcela )
   hb_Default( @nParcela , 1 )
   hb_Default( @cXParcela, [] )
   AAdd( ::aAbiPagIncorpLote, { cTParcela, nParcela, cXParcela } )
Return ( Len( ::aAbiPagIncorpLote ) )

/* XSD: <pag> e opcional (0-1); nao gera a tag vazia. */
METHOD fCria_PagamentoAbi()
   Local i, aItem

   If Len( ::aAbiPagImovel ) == 0 .and. Len( ::aAbiPagIncorpLote ) == 0
      Return (Nil)
   EndIf

   ::cXml+= [<pag>]
      For i:= 1 To Min( Len( ::aAbiPagImovel ), 99 )
          aItem:= ::aAbiPagImovel[ i ]
          ::cXml+= [<detPagImovel nDetPag="] + hb_NtoS( i ) + [">]
             ::cXml+= ::XmlTag( [tPag], Iif( !aItem[ 1 ] $ [01_02_03_04_05_06_07], [01], Left( aItem[ 1 ], 2 ) ) )                                    // aItem[ 1 ] )
             If !Empty( aItem[ 3 ] )
                ::cXml+= ::XmlTag( [xPag], Left( aItem[ 3 ], 120 ) )
             EndIf
             ::cXml+= ::XmlTag( [vPag], aItem[ 2 ], 2 )
          ::cXml+= [</detPagImovel>]
      Next

      For i:= 1 To Min( Len( ::aAbiPagIncorpLote ), 99 )
          aItem:= ::aAbiPagIncorpLote[ i ]
          ::cXml+= [<detPagIncorpLote nDetPag="] + hb_NtoS( i ) + [">]
             ::cXml+= ::XmlTag( [tParcela], Iif( !aItem[ 1 ] $ [Sinal_Entrada_Mensal_Bimestral_Trimestral_Quadrimestral_Semestral_Anual_Isolada_Chaves/entrega_Saldo residual_Associativo], [Sinal], Left( aItem[ 1 ], 16 ) ) )
             ::cXml+= ::XmlTag( [nParcela], aItem[ 2 ], 0 )
             If !Empty( aItem[ 3 ] )
                ::cXml+= ::XmlTag( [xParcela], Left( aItem[ 3 ], 400 ) )
             EndIf
          ::cXml+= [</detPagIncorpLote>]
      Next
   ::cXml+= [</pag>]
Return (Nil)

/* ==========================================================================
 *  total / infAdic / infRespTec / infNFeSupl / fechamento
 * ==========================================================================
 * XSD: <total> e opcional (0-1) e a sequencia e
 *   vTotalOperacao, vOperacIndiv, tribTot{...}, vNF
 * O tribTot NAO repete vTotalOperacao nem vOperacIndiv.
 */
METHOD fCria_TotaisAbi()
   ::cXml+= [<total>]
      ::cXml+= ::XmlTag( [vTotalOperacao], ::nAbiVTotalOperacao )
      ::cXml+= ::XmlTag( [vOperacIndiv]  , ::nAbiVOperacIndiv )

      ::cXml+= [<tribTot>]
         ::cXml+= ::XmlTag( [vRedAjusteIndiv], ::nAbiVRedAjusteIndiv )
         ::cXml+= ::XmlTag( [vRedSocialIndiv], ::nAbiVRedSocialIndiv )
         ::cXml+= ::XmlTag( [vBC]            , ::nVbcibs )
         ::cXml+= ::XmlTag( [vIBSUF]         , ::nAbiVIbsUf )
         ::cXml+= ::XmlTag( [vIBSMun]        , ::nAbiVIbsMun )
         ::cXml+= ::XmlTag( [vCBS]           , ::nAbiVCbs )
      ::cXml+= [</tribTot>]

      ::cXml+= ::XmlTag( [vNF], ::nVnf )
   ::cXml+= [</total>]
Return (Nil)

METHOD fCria_InformacoesAbi()
   Local i

   If Empty( ::cInfFisc ) .and. Empty( ::cInfcpl ) .and. Len( ::aAbiObsCont ) == 0 .and. Len( ::aAbiObsFisco ) == 0
      Return (Nil)
   EndIf

   ::cXml+= [<infAdic>]
      If !Empty( ::cInfFisc )
         ::cXml+= ::XmlTag( [infAdFisco] , Left(StrTran(::cInfFisc, Hb_Eol(), "; "), 5000))
      EndIf
      If !Empty( ::cInfcpl )
         ::cXml+= ::XmlTag( [infCpl] , Left(StrTran(::cInfcpl, Hb_Eol(), '; '), 5000))
      EndIf

      For i:= 1 To Min( Len( ::aAbiObsCont ), 10 )
          ::cXml+= [<obsCont xCampo="] + Left( ::fRetiraAcento( ::aAbiObsCont[ i, 1 ] ), 20 ) + [">]
             ::cXml+= ::XmlTag( [xTexto], Left( ::aAbiObsCont[ i, 2 ], 60 ) )
          ::cXml+= [</obsCont>]
      Next

      For i:= 1 To Min( Len( ::aAbiObsFisco ), 10 )
          ::cXml+= [<obsFisco xCampo="] + Left( ::fRetiraAcento( ::aAbiObsFisco[ i, 1 ] ), 20 ) + [">]
             ::cXml+= ::XmlTag( [xTexto], Left( ::aAbiObsFisco[ i, 2 ], 60 ) )
          ::cXml+= [</obsFisco>]
      Next
   ::cXml+= [</infAdic>]
Return (Nil)

/*
 * XSD: <infNFeSupl> e OBRIGATORIO e fica fora do <infNFeABI>, entre ele e a
 * <ds:Signature>. O qrCode tem de 100 a 600 caracteres e a urlChave de 21 a 85.
 */
METHOD fCria_SuplementaresAbi()
   Local cUrl:= AllTrim( ::cAbiUrlChave ), cQr

   If Empty( cUrl )
      cUrl:= AllTrim( Iif( Left( ::cAmbiente, 1 ) == [1], ::cAbiUrlChaveProd, ::cAbiUrlChaveHom ) )   // ZX03-10: endereco depende do tpAmb
   EndIf

   If Empty( cUrl )
      Return (Nil)
   EndIf

   cQr:= cUrl + [/qrcode?chNFeABI=] + ::cId + [&tpAmb=] + Left(::cAmbiente, 1)

   If ::cTpemis == [9]
      cQr+= [|] + SubStr( DToS( ::dDataE ), 7, 2 )
      cQr+= [|] + AllTrim( Str( ::nVnf, 15, 2 ) )
   EndIf

   ::cXml+= [<infNFeSupl>]
      ::cXml+= "<qrCode><![CDATA[" + cQr + "]]></qrCode>"                                                   // ZX02
      ::cXml+= ::XmlTag( [urlChave], Left( cUrl, 85 ) )
   ::cXml+= [</infNFeSupl>]
Return (Nil)

METHOD fCria_FechamentoAbi()
   ::cXml+= [</infNFeABI>]
   ::fCria_SuplementaresAbi()
   ::cXml+= [</NFeABI>]
Return (Nil)

/* ==========================================================================
 *  CALCULOS DERIVADOS
 * ==========================================================================
 * Aplica as formulas que a Sefaz recalcula. Chamar DEPOIS de carregar os
 * transmitentes / adquirentes e ANTES dos fCria_...
 *
 *   vRedAjusteImovel = vInicial + vITBI + vLaudemio + vContrap   (XSD)
 *   vOperacIndiv     = vTotalOperacao * proporcao / pTransImovel
 *   vTornaIndiv      = vTorna * proporcao / pTransImovel
 *   vRedAjusteIndiv  = (proporcao/100) * vRedAjusteImovel
 *   vRedSocialIndiv  = MIN( teto * proporcao ; vOperacIndiv - vRedAjusteIndiv )
 *   vBC              = vOperacIndiv - vRedAjusteIndiv - vRedSocialIndiv
 *   vIBSUF/vIBSMun/vCBS = vBC * aliquota efetiva / 100
 *   vNF              = vOperacIndiv + vIBSUF + vIBSMun + vCBS
 *
 * As aliquotas sao percentuais; dai o "/ 100" que o manual omite ao escrever
 * "vIBSUF = pAliqEfet * vBC".
 */
METHOD fCalcula_Abi()
   Local nPart, nPos, cMod:= PadL( AllTrim( ::cAbiModOper ), 2, [0] ), lTorna:= ( ::cAbiIndTorna == [1] ), nProp:= Iif( ::nAbiPTransImovel == 0, 100, ::nAbiPTransImovel )

   If cMod == [02]
      nPos := AScan( ::aAbiAdquirente, { | e | e[ 4 ] == [1] } )
      nPart:= Iif( nPos == 0, nProp, ::aAbiAdquirente[ nPos, 3 ] )
   Else
      nPos := AScan( ::aAbiTransmit, { | e | e[ 4 ] == [1] } )
      nPart:= Iif( nPos == 0, nProp, ::aAbiTransmit[ nPos, 3 ] )
   EndIf

   ::nAbiVRedAjusteImovel:= Round( ::nAbiVInicial + ::nAbiVItbi + ::nAbiVLaudemio + ::nAbiVContrap, 2 )

   ::nAbiVOperacIndiv:= Round( ::nAbiVTotalOperacao * nPart / nProp, 2 )
   ::nAbiVTornaIndiv := Iif( lTorna, Round( ::nAbiVTorna * nPart / nProp, 2 ), 0 )

   If cMod == [03] .or. lTorna
      ::nAbiVRedAjusteIndiv:= 0
   Else
      ::nAbiVRedAjusteIndiv:= Round( ( nPart / 100 ) * ::nAbiVRedAjusteImovel, 2 )
   EndIf

   If ::cAbiIndRedSocial == [1] .and. cMod # [03] .and. !lTorna .and. !( PadL( AllTrim( ::cAbiImovEnquadr ), 2, [0] ) $ [02_04] )
      ::nAbiVRedSocialIndiv:= Round( Min( ::nAbiTetoRedSocial * ( nPart / 100 ), ::nAbiVOperacIndiv - ::nAbiVRedAjusteIndiv ), 2 )
      If ::nAbiVRedSocial == 0
         ::nAbiVRedSocial:= ::nAbiVRedSocialIndiv
      EndIf
   Else
      ::nAbiVRedSocialIndiv:= 0
   EndIf

   Do Case
      Case cMod == [03]
           ::nVbcibs:= ::nAbiVOperacIndiv
      Case lTorna
           ::nVbcibs:= ::nAbiVTornaIndiv
      Case cMod == [02] .and. ::nAbiVRedAjusteImovel == 0
           ::nVbcibs:= 0
      Otherwise
           ::nVbcibs:= Round( ::nAbiVOperacIndiv - ::nAbiVRedAjusteIndiv - ::nAbiVRedSocialIndiv, 2 )
   EndCase

   ::nAbiVIbsUf := Round( ::nVbcibs * ( ::nAbiPIbsUf  * ( 1 - ::nAbiPRedAliqUf  / 100 ) ) / 100, 2 )
   ::nAbiVIbsMun:= Round( ::nVbcibs * ( ::nPibsmun * ( 1 - ::nAbiPRedAliqMun / 100 ) ) / 100, 2 )
   ::nAbiVCbs   := Round( ::nVbcibs * ( ::nAbiPCbs    * ( 1 - ::nAbiPRedAliqCbs / 100 ) ) / 100, 2 )

   ::nVnf:= Round( ::nAbiVOperacIndiv + ::nAbiVIbsUf + ::nAbiVIbsMun + ::nAbiVCbs, 2 )
Return (Nil)

/* ==========================================================================
 *  EVENTO - PAGAMENTO DE PARCELA
 * ========================================================================== 
 * Devolve o <detEvento> do evento de Pagamento de Parcela.
 *
 * XSD (eventoNFeABI_v1.00.xsd): a raiz do pedido e <evento>, com
 * infEvento{ cOrgao, tpAmb, CNPJ|CPF, chNFeABI, dhEvento, tpEvento,
 * nSeqEvento, verEvento, detEvento@versaoEvento } + ds:Signature.
 *
 * Tres detalhes que diferem da NF-e:
 *   - a tag e <chNFeABI>, nao <chNFe>
 *   - nSeqEvento tem pattern [1-9][0-9]{0,2}: NAO completar com zero a
 *     esquerda, ao contrario do StrZero(n,2) usado na NF-e
 *   - o Id e ID + tpEvento(6) + chave(44) + nSeq sem zeros a esquerda
 *
 * Este metodo devolve apenas o miolo <detEvento>; o envelope <evento> e a
 * assinatura ficam com a classe de transmissao.
 */
METHOD fCria_EventoPagParcelaAbi( nOriginal, nAcrescimos, dPagto )
   Local cXml:= [], nTotalPago, nOper, nRedAj, nRedSoc, nBc, nTot:= Iif( ::nAbiVTotalOperacao == 0, 1, ::nAbiVTotalOperacao )

   hb_Default( @nAcrescimos, 0 )
   hb_Default( @dPagto     , Date() )

   nTotalPago:= Round( nOriginal + nAcrescimos, 2 )

   nOper  := Round( ::nAbiVOperacIndiv    * nTotalPago / nTot, 2 )
   nRedAj := Round( ::nAbiVRedAjusteIndiv * nOriginal  / nTot, 2 )
   nRedSoc:= Round( ::nAbiVRedSocialIndiv * nOriginal  / nTot, 2 )
   nBc    := Round( nOper - nRedAj - nRedSoc, 2 )

   cXml+= [<EventoPagParcela>]
      cXml+= ::XmlTag( [vOriginalParcela] , nOriginal, 2 )
      If nAcrescimos > 0
         cXml+= ::XmlTag( [vAcrescimos]   , nAcrescimos, 2 )
      EndIf
      cXml+= ::XmlTag( [vTotalPagoParcela], nTotalPago, 2 )
      cXml+= ::XmlTag( [dataPagParcela]   , ::DateXml( dPagto ) )

      cXml+= [<gIBSCBS>]
         cXml+= ::XmlTag( [vOperacIndiv]   , nOper, 2 )
         cXml+= ::XmlTag( [vRedAjusteIndiv], nRedAj, 2 )
         cXml+= ::XmlTag( [vRedSocialIndiv], nRedSoc, 2 )
         cXml+= ::XmlTag( [vBC]            , nBc, 2 )

         cXml+= [<gIBSUF>]
            cXml+= ::XmlTag( [pIBSUF], ::nAbiPIbsUf, 4 )
            cXml+= [<gRed>]
               cXml+= ::XmlTag( [pRedAliq] , ::nAbiPRedAliqUf, 4 )
               cXml+= ::XmlTag( [pAliqEfet], ::nAbiPIbsUf * ( 1 - ::nAbiPRedAliqUf / 100 ), 4 )
            cXml+= [</gRed>]
            cXml+= ::XmlTag( [vIBSUF], Round( nBc * ::nAbiPIbsUf * ( 1 - ::nAbiPRedAliqUf / 100 ) / 100, 2 ), 2 )
         cXml+= [</gIBSUF>]

         cXml+= [<gIBSMun>]
            cXml+= ::XmlTag( [pIBSMun], ::nPibsmun, 4 )
            cXml+= [<gRed>]
               cXml+= ::XmlTag( [pRedAliq] , ::nAbiPRedAliqMun, 4 )
               cXml+= ::XmlTag( [pAliqEfet], ::nPibsmun * ( 1 - ::nAbiPRedAliqMun / 100 ), 4 )
            cXml+= [</gRed>]
            cXml+= ::XmlTag( [vIBSMun], Round( nBc * ::nPibsmun * ( 1 - ::nAbiPRedAliqMun / 100 ) / 100, 2 ), 2 )
         cXml+= [</gIBSMun>]

         cXml+= [<gCBS>]
            cXml+= ::XmlTag( [pCBS], ::nAbiPCbs, 4 )
            cXml+= [<gRed>]
               cXml+= ::XmlTag( [pRedAliq] , ::nAbiPRedAliqCbs, 4 )
               cXml+= ::XmlTag( [pAliqEfet], ::nAbiPCbs * ( 1 - ::nAbiPRedAliqCbs / 100 ), 4 )
            cXml+= [</gRed>]
            cXml+= ::XmlTag( [vCBS], Round( nBc * ::nAbiPCbs * ( 1 - ::nAbiPRedAliqCbs / 100 ) / 100, 2 ), 2 )
         cXml+= [</gCBS>]
      cXml+= [</gIBSCBS>]
   cXml+= [</EventoPagParcela>]
Return ( cXml )


* ---------------> Metodo Interno de Conexao Web Centralizado <--------------- *
METHOD fEnviaRequisicao(cMetodo, cUrl, cDados, lUsaCertificado)
   Local oServer, oErr, lOk:= .F., cRetorno:= []

   hb_Default(@cDados         , [])
   hb_Default(@cMetodo        , [POST])
   hb_Default(@lUsaCertificado, .F.)

   BEGIN SEQUENCE WITH __BreakBlock()
      oServer:= Win_OleCreateObject([MSXML2.ServerXMLHTTP.6.0])
      lOk:= .T.
   ENDSEQUENCE

   If !lOk
      Return ([ERRO|Falha ao criar objeto MSXML2.ServerXmlHTTP.6.0])
   Endif

   If lUsaCertificado
      If ::cCertNomecer # Nil .and. !Empty(::cCertNomecer) .and. ::cCertNomecer # [NENHUM]
         oServer:setOption(3, [CURRENT_USER\MY\] + ::cCertNomecer)
      Else
         Return ([ERRO|Certificado nao encontrado ou configuracao invalida])
      Endif
   Endif

   oServer:SetTimeOuts(15000, 15000, 15000, 15000)

   lOk:= .F.
   BEGIN SEQUENCE WITH __BreakBlock()
      oServer:Open(cMetodo, cUrl, .F.)
      lOk:= .T.
   ENDSEQUENCE

   If !lOk
      Return ([ERRO|Falha no Open() para a URL: ] + cUrl)
   Endif

   If cMetodo == [POST]
      oServer:SetRequestHeader([Content-Type], [application/soap+xml; charset=utf-8])
   Endif

   lOk:= .F.
   BEGIN SEQUENCE WITH __BreakBlock()
      If Empty(cDados)
         oServer:Send()
      Else
         oServer:Send(cDados)
      Endif
      lOk:= .T.
   ENDSEQUENCE

   If !lOk
      Return ([ERRO|Falha no envio (Send) para a URL: ] + cUrl)
   Endif 

   cRetorno:= oServer:ResponseBody
   If Empty(cRetorno)
      cRetorno:= oServer:ResponseText
   Endif
Return (cRetorno)

* ----> Metodo para Retirar Caracteres/Sinais de uma String <----------------- *
METHOD fRetiraSinal(cStr, cEliminar)
   hb_Default(@cEliminar, "°ºª /;-:,\.(){}[]`´?' ")
Return (CharRem(cEliminar, cStr))

* -----------------------> Metodo Retira acentos de uma string <-------------- *
METHOD fRetiraAcento(cStr)
   Local aLetraCAc:= {[Á],[À],[Ä],[Ã],[Â],[É],[È],[Ë],[Ê],[&],[Í],[Ì],[Ï],[Î],[Ó],[Ò],[Ö],[Õ],[Ô],[Ú],[Ù],[Ü],[Û],[Ç],[Ñ],[Ý],[á],[à],[ä],[ã],[â],[é],[è],[ë],[ƒ],[ê],[í],[ì],[ï],[î],[ó],[ò],[ö],[õ],[ô],[ú],[ù],[ü],[û],[ç],[ñ],[ý],[ÿ],[º] ,[ª] ,[‡],[Æ],[¡],[£],[ÿ],[ ],[á],[ ] ,[ ],[ ],[‚],[ˆ],[“],[¢],[…],[°],[A³],[A§],[Ai],[A©],[Ao.],[’],[´],[j] + Chr(160),[J] + Chr(160),Chr(160)}
   Local aLetraSAc:= {[A],[A],[A],[A],[A],[E],[E],[E],[E],[E],[I],[I],[I],[I],[O],[O],[O],[O],[O],[U],[U],[U],[U],[C],[N],[Y],[a],[a],[a],[a],[a],[e],[e],[e],[a],[e],[i],[i],[i],[i],[o],[o],[o],[o],[o],[u],[u],[u],[u],[c],[n],[y],[y],[o.],[a.],[c],[a],[i],[u],[a],[a],[a],[E ],[a],[ ],[e],[e],[o],[o],[a],[],[o],[c],[a],[e],[u],[],[], [ja], [Ja], [a]}, i

   Hb_Default( @cStr, [] )

   For i = 1 To Len( aLetraCAc )
       cStr:= StrTran( cStr, aLetraCAc[i], aLetraSAc[i] )
   Next
Return (cStr)

* -------------> Metodo para Gerar uma tag XML com tratamento de tipos <------ *
METHOD XmlTag(cTag, xValue, nDecimals, lConvert)
   Local cXml

   hb_Default(@nDecimals, 2)
   hb_Default(@lConvert, .T.)

   If lConvert
      If ValType(xValue) == "D"
         xValue:= ::DateXml(xValue)
      Elseif ValType(xValue) == "N"
         xValue:= NumberXml(xValue, nDecimals)
      Else
         xValue:= ::fRetiraAcento(::StringXML(xValue))
      EndIf
   EndIf

   If Len(xValue) == 0
      cXml:= "<" + cTag + "/>"
   Else
      cXml:= "<" + cTag + ">" + xValue + "</" + cTag + ">"
   EndIf
Return (cXml)

* -------------> Metodo Converte data para formato XML <---------------------- *
METHOD DateXml(dDate)
Return (Transf(Dtos(dDate), "@R 9999-99-99"))

* -------------> Metodo Converte número para formato XML <-------------------- *
Static Function NumberXml(nValue, nDecimals)
   hb_Default(@nDecimals, 0)

   If nValue < 0
      nValue:= 0
   EndIf
Return (Ltrim(Str(nValue, 16, nDecimals)))

* -------------> Metodo Trata caracteres especiais para XML <----------------- *
METHOD StringXML(cTexto)
   cTexto:= AllTrim(cTexto)

   Do While Space(2) $ cTexto
      cTexto:= StrTran(cTexto, Space(2), Space(1))
   Enddo

   cTexto:= StrTran(cTexto, [&], "&amp;")
   cTexto:= StrTran(cTexto, ["], "&quot;")
   cTexto:= StrTran(cTexto, "'", "&#39;")
   cTexto:= StrTran(cTexto, "<", "&lt;")
   cTexto:= StrTran(cTexto, ">", "&gt;")
   cTexto:= StrTran(cTexto, "°", "&#176;")
   cTexto:= StrTran(cTexto, "ª", "&#170;")
Return (cTexto)

* -------------> Metodo Converte data e hora para XML <----------------------- *
METHOD DateTimeXml(dDate, cTime, cUF, lUTC, cUserTimeZone)
   Local cText, lHorarioVerao

   hb_Default(@dDate, Date())
   hb_Default(@cTime, Time())
   hb_Default(@cUF, "SP")
   hb_Default(@lUTC, .T.)

   lHorarioVerao:= (dDate >= ::HorarioVeraoInicio(Year(dDate)) .or. dDate <= ::HorarioVeraoTermino(Year(dDate)-1))
   cText:= Transf(Dtos(dDate), "@R 9999-99-99") + "T" + cTime

   Do Case
      Case !Empty(cUserTimeZone) ; cText += cUserTimeZone
      Case !lUTC ; cText += []
      Case cUF $ "AC" ; cText += "-05:00"
      Case cUF $ "MT,MS" .and. lHorarioVerao ; cText += "-03:00"
      Case cUF $ "DF,ES,GO,MG,PR,RJ,RS,SC" .and. lHorarioVerao ; cText += "-02:00"
      Otherwise ; cText += "-03:00"
   Endcase
Return (cText)

* -------------> Metodo Domingo de Páscoa <----------------------------------- *
METHOD DomingoDePascoa(nAno)
   Local nA,nB,nC,nD,nE,nF,nG,nH,nI,nK,nL,nM,nMes,nDia

   nA:= nAno % 19
   nB:= Int(nAno / 100)
   nC:= nAno % 100
   nD:= Int(nB / 4)
   nE:= nB % 4
   nF:= Int((nB + 8) / 25)
   nG:= Int((nB - nF + 1) / 3)
   nH:= (19 * nA + nB - nD - nG + 15) % 30
   nI:= Int(nC / 4)
   nK:= nC % 4
   nL:= (32+2*nE+2*nI-nH-nK) % 7
   nM:= Int((nA+11*nH+22*nL) / 451)
   nMes:= Int((nH+nL-7*nM+114) / 31)
   nDia:= ((nH+nL-7*nM+114)%31) + 1
Return (Stod(StrZero(nAno ,4) + StrZero(nMes, 2)+ StrZero(nDia, 2)))

* -------------> Metodo Terça de Carnaval <----------------------------------- *
METHOD TercaDeCarnaval(nAno)
Return (::DomingoDePascoa(nAno) - 47)

* -------------> Metodo Horário de verão início <----------------------------- *
METHOD HorarioVeraoInicio(nAno)
   Local dPrimeiroDeOutubro, dPrimeiroDomingoDeOutubro, dTerceiroDomingoDeOutubro

   If nAno == 2018
      dTerceiroDomingoDeOutubro:= Stod("20181104")
   Else
      dPrimeiroDeOutubro       := Stod(StrZero(nAno, 4) + "1001")
      dPrimeiroDomingoDeOutubro:= dPrimeiroDeOutubro + IIF(Dow(dPrimeiroDeOutubro) == 1, 0, 7 - Dow(dPrimeiroDeOutubro) + 1)
      dTerceiroDomingoDeOutubro:= dPrimeiroDomingoDeOutubro + 14
   EndIf
Return (dTerceiroDomingoDeOutubro)

* -------------> Metodo Horário de verão término <---------------------------- *
METHOD HorarioVeraoTermino(nAno)
   Local dPrimeiroDeFevereiro, dPrimeiroDomingoDeFevereiro, dTerceiroDomingoDeFevereiro

   dPrimeiroDeFevereiro       := Stod(StrZero(nAno + 1, 4) + "0201")
   dPrimeiroDomingoDeFevereiro:= dPrimeiroDeFevereiro + IIF(Dow(dPrimeiroDeFevereiro) == 1, 0, 7 - Dow(dPrimeiroDeFevereiro) + 1)
   dTerceiroDomingoDeFevereiro:= dPrimeiroDomingoDeFevereiro + 14

   If dTerceiroDomingoDeFevereiro == ::TercaDeCarnaval(nAno + 1) - 2
      dTerceiroDomingoDeFevereiro += 7
   EndIf
Return (dTerceiroDomingoDeFevereiro)

* -------------> Metodo Cálculo de dígito módulo 11 <------------------------- *
METHOD CalculaDigito(cNumero, cModulo)
   Local nFator:= 2, nPos:= 0, nSoma:= 0, nResto:= 0, nModulo:= 0, cCalculo
 
   hb_Default(@cModulo, [11])

   If Empty(cNumero)
      Return ([])
   EndIf

   nModulo := Val(cModulo)
   cCalculo:= AllTrim(cNumero)

   If nModulo == 10
      For nPos:= Len(cCalculo) TO 1 STEP -1
          nSoma += Val(Substr(cCalculo, nPos, 1)) * nFator
          nFator+= 1
      Next
   Else
      For nPos:= Len(cCalculo) TO 1 STEP -1
         nSoma += (Asc(Substr(cCalculo, nPos, 1)) - 48) * nFator
         If nFator == 9
            nFator:= 2
         Else
            nFator += 1
         EndIf
      Next
   EndIf

   nResto:= 11 - Mod(nSoma, 11)
   If nResto > 9
      nResto:= 0
   EndIf
Return (Str(nResto, 1))

* -------------> Metodo Retorna somente números de uma string <--------------- *
METHOD SoNumero(cTxt)
   Local cSoNumeros:= [], cChar

   hb_Default(@cTxt, [])

   For EACH cChar IN cTxt
       If cChar $ "0123456789"
          cSoNumeros += cChar
       EndIf
   Next
Return (cSoNumeros)

* -------------> Metodo Retorna somente números e letras (CNPJ) <------------- *
METHOD SoNumeroCnpj(cTxt)
   Local cSoNumeros:= [], cChar

   hb_Default(@cTxt, [])
   cTxt:= Upper(cTxt)

   For EACH cChar IN cTxt
       If (cChar >= "0" .and. cChar <= "9") .or. (cChar >= "A" .and. cChar <= "Z")
          cSoNumeros += cChar
       EndIf
   Next
Return (cSoNumeros)

* ---> Fim da Alteração da função original da sefazclass - ze_miscfunc.prg <-- *

Static Function Malc_At( cSearch, cText, nStart )
   Local nPos

   hb_Default( @nStart, 1 )
   IF nStart <= 1
      Return At( cSearch, cText )
   ENDIF

   nPos := At( cSearch, SubStr( cText, nStart ) )
Return (IIf( nPos == 0, 0, nPos + nStart - 1 ))

Static Function Malc_Hash()
Return (hb_Hash())

Static Function Malc_HHasKey( hHash, xKey )
Return (ValType( hHash ) == "H" .AND. hb_HHasKey( hHash, xKey ))

Static Function CertNativeToken(cDados, nToken)
   Local nPos:= 1, nStart:= 1, nAtual:= 1

   Do While nAtual < nToken
      nPos:= At(Chr(9), SubStr(cDados, nStart))
      If nPos == 0
         Return []
      Endif
      nStart += nPos
      nAtual++
   Enddo

   nPos:= At(Chr(9), SubStr(cDados, nStart))
   If nPos == 0
      Return SubStr(cDados, nStart)
   Endif
Return (SubStr(cDados, nStart, nPos - 1))

#pragma BEGINDUMP

#include "hbapi.h"
#define WIN32_LEAN_AND_MEAN
#include <windows.h>
#include <wincrypt.h>
#include <ctype.h>
#include <string.h>

#ifdef _MSC_VER
#pragma comment( lib, "advapi32.lib" )
#pragma comment( lib, "crypt32.lib" )
#endif

#ifndef CERT_NCRYPT_KEY_SPEC
#define CERT_NCRYPT_KEY_SPEC 0xFFFFFFFF
#endif

#ifndef CRYPT_STRING_BASE64
#define CRYPT_STRING_BASE64 0x00000001
#endif

#ifndef CRYPT_STRING_NOCRLF
#define CRYPT_STRING_NOCRLF 0x40000000
#endif

typedef PCCERT_CONTEXT ( WINAPI * PFN_CRYPTUIDLGSELECTCERT )(
   HCERTSTORE hCertStore,
   HWND hwnd,
   LPCWSTR pwszTitle,
   LPCWSTR pwszDisplayString,
   DWORD dwDontUseColumn,
   DWORD dwFlags,
   void * pvReserved );

static PCCERT_CONTEXT nfse_select_cert_dialog(
   HCERTSTORE hCertStore,
   HWND hwnd,
   LPCWSTR pwszTitle,
   LPCWSTR pwszDisplayString,
   DWORD dwDontUseColumn,
   DWORD dwFlags,
   void * pvReserved )
{
   HMODULE hCryptUI = LoadLibraryA( "cryptui.dll" );
   PFN_CRYPTUIDLGSELECTCERT pfnSelect = NULL;
   PCCERT_CONTEXT pRes = NULL;

   if( ! hCryptUI )
      return NULL;

   pfnSelect = ( PFN_CRYPTUIDLGSELECTCERT ) GetProcAddress( hCryptUI, "CryptUIDlgSelectCertificateFromStore" );
   if( pfnSelect )
      pRes = pfnSelect( hCertStore, hwnd, pwszTitle, pwszDisplayString, dwDontUseColumn, dwFlags, pvReserved );

   FreeLibrary( hCryptUI );
   return pRes;
}

static void nfse_hex_from_blob_reversed( const BYTE * pData, DWORD cbData, char * out )
{
   static const char * hex = "0123456789ABCDEF";
   DWORD i, j = 0;

   for( i = cbData; i > 0; --i )
   {
      BYTE b = pData[ i - 1 ];
      out[ j++ ] = hex[ ( b >> 4 ) & 0x0F ];
      out[ j++ ] = hex[ b & 0x0F ];
   }
   out[ j ] = '\0';
}

static void nfse_hex_from_blob_direct( const BYTE * pData, DWORD cbData, char * out )
{
   static const char * hex = "0123456789ABCDEF";
   DWORD i, j = 0;

   for( i = 0; i < cbData; ++i )
   {
      BYTE b = pData[ i ];
      out[ j++ ] = hex[ ( b >> 4 ) & 0x0F ];
      out[ j++ ] = hex[ b & 0x0F ];
   }
   out[ j ] = '\0';
}

static void nfse_normalize_serial( const char * in, char * out, DWORD outSize )
{
   DWORD j = 0;

   while( *in && j + 1 < outSize )
   {
      unsigned char ch = ( unsigned char ) *in++;
      if( isxdigit( ch ) )
         out[ j++ ] = ( char ) toupper( ch );
   }
   out[ j ] = '\0';
}

static void nfse_return_last_error( const char * prefix )
{
   char msg[ 128 ];
   wsprintfA( msg, "%s WindowsError=%lu", prefix, GetLastError() );
   hb_retc( msg );
}

static void nfse_filetime_to_yyyymmdd( const FILETIME * ft, char * out )
{
   SYSTEMTIME st;
   FileTimeToSystemTime( ft, &st );
   wsprintfA( out, "%04u%02u%02u", st.wYear, st.wMonth, st.wDay );
}

static void nfse_append_field( char * out, DWORD outSize, const char * value, BOOL withTab )
{
   if( value )
      lstrcatA( out, value );
   if( withTab )
      lstrcatA( out, "\t" );
}

HB_FUNC( SELECIONARCERTIFICADONATIVE )
{
   HCERTSTORE hStore = NULL;
   PCCERT_CONTEXT pCert = NULL;
   DWORD needed = 0;
   char subject[ 1024 ];
   char issuer[ 1024 ];
   char validFrom[ 16 ];
   char validTo[ 16 ];
   char thumb[ 128 ];
   char serial[ 256 ];
   char version[ 16 ];
   char archived[ 2 ];
   BYTE hash[ 64 ];
   DWORD hashLen = sizeof( hash );
   char result[ 4096 ];

   subject[ 0 ] = issuer[ 0 ] = validFrom[ 0 ] = validTo[ 0 ] = '\0';
   thumb[ 0 ] = serial[ 0 ] = version[ 0 ] = archived[ 0 ] = result[ 0 ] = '\0';

   hStore = CertOpenStore( CERT_STORE_PROV_SYSTEM_A, 0, 0,
                           CERT_SYSTEM_STORE_CURRENT_USER | CERT_STORE_READONLY_FLAG, "MY" );
   if( ! hStore )
   {
      nfse_return_last_error( "ERRO_CERTIFICADO: nao foi possivel abrir o repositorio MY." );
      return;
   }

   pCert = nfse_select_cert_dialog( hStore, NULL,
                                                 L"Selecione o certificado para uso da NF-e / DF-e",
                                                 L"Selecione o certificado digital",
                                                 0, 0, NULL );
   if( ! pCert )
   {
      CertCloseStore( hStore, 0 );
      hb_retc( "ERRO_CERTIFICADO: certificado nao selecionado." );
      return;
   }

   CertNameToStrA( X509_ASN_ENCODING | PKCS_7_ASN_ENCODING,
                   &pCert->pCertInfo->Subject,
                   CERT_X500_NAME_STR | CERT_NAME_STR_REVERSE_FLAG,
                   subject, sizeof( subject ) );

   CertNameToStrA( X509_ASN_ENCODING | PKCS_7_ASN_ENCODING,
                   &pCert->pCertInfo->Issuer,
                   CERT_X500_NAME_STR | CERT_NAME_STR_REVERSE_FLAG,
                   issuer, sizeof( issuer ) );

   nfse_filetime_to_yyyymmdd( &pCert->pCertInfo->NotBefore, validFrom );
   nfse_filetime_to_yyyymmdd( &pCert->pCertInfo->NotAfter, validTo );

   if( CertGetCertificateContextProperty( pCert, CERT_HASH_PROP_ID, hash, &hashLen ) )
      nfse_hex_from_blob_direct( hash, hashLen, thumb );

   nfse_hex_from_blob_reversed( pCert->pCertInfo->SerialNumber.pbData,
                                pCert->pCertInfo->SerialNumber.cbData,
                                serial );

   wsprintfA( version, "%lu", pCert->pCertInfo->dwVersion + 1 );

   needed = 0;
   archived[ 0 ] = CertGetCertificateContextProperty( pCert, CERT_ARCHIVED_PROP_ID, NULL, &needed ) ? '1' : '0';
   archived[ 1 ] = '\0';

   nfse_append_field( result, sizeof( result ), subject, TRUE );
   nfse_append_field( result, sizeof( result ), issuer, TRUE );
   nfse_append_field( result, sizeof( result ), validFrom, TRUE );
   nfse_append_field( result, sizeof( result ), validTo, TRUE );
   nfse_append_field( result, sizeof( result ), thumb, TRUE );
   nfse_append_field( result, sizeof( result ), serial, TRUE );
   nfse_append_field( result, sizeof( result ), version, TRUE );
   nfse_append_field( result, sizeof( result ), archived, FALSE );

   hb_retc( result );

   CertFreeCertificateContext( pCert );
   CertCloseStore( hStore, 0 );
}

HB_FUNC( LERCERTIFICADOPFXNATIVE )
{
   const char * fileName = hb_parc( 1 );
   const char * password = hb_parc( 2 );
   HANDLE hFile = INVALID_HANDLE_VALUE;
   DWORD fileSize = 0;
   DWORD bytesRead = 0;
   BYTE * fileData = NULL;
   CRYPT_DATA_BLOB pfxBlob;
   WCHAR wPassword[ 512 ];
   HCERTSTORE hPfxStore = NULL;
   PCCERT_CONTEXT pCert = NULL;
   PCCERT_CONTEXT pIter = NULL;
   PCCERT_CONTEXT pFirst = NULL;
   PCCERT_CONTEXT pWithKey = NULL;
   DWORD needed = 0;
   char subject[ 1024 ];
   char issuer[ 1024 ];
   char validFrom[ 16 ];
   char validTo[ 16 ];
   char thumb[ 128 ];
   char serial[ 256 ];
   char version[ 16 ];
   char archived[ 2 ];
   BYTE hash[ 64 ];
   DWORD hashLen = sizeof( hash );
   char result[ 4096 ];

   if( ! fileName || ! *fileName )
   {
      hb_retc( "ERRO_PFX: arquivo PFX nao informado." );
      return;
   }

   subject[ 0 ] = issuer[ 0 ] = validFrom[ 0 ] = validTo[ 0 ] = '\0';
   thumb[ 0 ] = serial[ 0 ] = version[ 0 ] = archived[ 0 ] = result[ 0 ] = '\0';

   hFile = CreateFileA( fileName, GENERIC_READ, FILE_SHARE_READ, NULL, OPEN_EXISTING, FILE_ATTRIBUTE_NORMAL, NULL );
   if( hFile == INVALID_HANDLE_VALUE )
   {
      nfse_return_last_error( "ERRO_PFX: nao foi possivel abrir o arquivo." );
      return;
   }

   fileSize = GetFileSize( hFile, NULL );
   if( fileSize == INVALID_FILE_SIZE || fileSize == 0 )
   {
      CloseHandle( hFile );
      hb_retc( "ERRO_PFX: arquivo PFX vazio ou invalido." );
      return;
   }

   fileData = ( BYTE * ) hb_xgrab( fileSize );
   if( ! ReadFile( hFile, fileData, fileSize, &bytesRead, NULL ) || bytesRead != fileSize )
   {
      hb_xfree( fileData );
      CloseHandle( hFile );
      nfse_return_last_error( "ERRO_PFX: falha ao ler o arquivo." );
      return;
   }
   CloseHandle( hFile );

   pfxBlob.cbData = fileSize;
   pfxBlob.pbData = fileData;

   MultiByteToWideChar( CP_ACP, 0, password ? password : "", -1, wPassword, sizeof( wPassword ) / sizeof( WCHAR ) );

   hPfxStore = PFXImportCertStore( &pfxBlob, wPassword, 0 );
   hb_xfree( fileData );

   if( ! hPfxStore )
   {
      nfse_return_last_error( "ERRO_PFX: senha invalida ou falha ao importar PFX em memoria." );
      return;
   }

   while( ( pIter = CertEnumCertificatesInStore( hPfxStore, pIter ) ) != NULL )
   {
      DWORD cbKeyProv = 0;

      if( ! pFirst )
         pFirst = CertDuplicateCertificateContext( pIter );

      if( ! pWithKey && CertGetCertificateContextProperty( pIter, CERT_KEY_PROV_INFO_PROP_ID, NULL, &cbKeyProv ) )
         pWithKey = CertDuplicateCertificateContext( pIter );
   }

   if( pWithKey )
   {
      pCert = pWithKey;
      if( pFirst )
         CertFreeCertificateContext( pFirst );
   }
   else
   {
      pCert = pFirst;
   }

   if( ! pCert )
   {
      CertCloseStore( hPfxStore, 0 );
      hb_retc( "ERRO_PFX: nenhum certificado encontrado no PFX." );
      return;
   }

   CertNameToStrA( X509_ASN_ENCODING | PKCS_7_ASN_ENCODING,
                   &pCert->pCertInfo->Subject,
                   CERT_X500_NAME_STR | CERT_NAME_STR_REVERSE_FLAG,
                   subject, sizeof( subject ) );

   CertNameToStrA( X509_ASN_ENCODING | PKCS_7_ASN_ENCODING,
                   &pCert->pCertInfo->Issuer,
                   CERT_X500_NAME_STR | CERT_NAME_STR_REVERSE_FLAG,
                   issuer, sizeof( issuer ) );

   nfse_filetime_to_yyyymmdd( &pCert->pCertInfo->NotBefore, validFrom );
   nfse_filetime_to_yyyymmdd( &pCert->pCertInfo->NotAfter, validTo );

   if( CertGetCertificateContextProperty( pCert, CERT_HASH_PROP_ID, hash, &hashLen ) )
      nfse_hex_from_blob_direct( hash, hashLen, thumb );

   nfse_hex_from_blob_reversed( pCert->pCertInfo->SerialNumber.pbData,
                                pCert->pCertInfo->SerialNumber.cbData,
                                serial );

   wsprintfA( version, "%lu", pCert->pCertInfo->dwVersion + 1 );

   needed = 0;
   archived[ 0 ] = CertGetCertificateContextProperty( pCert, CERT_ARCHIVED_PROP_ID, NULL, &needed ) ? '1' : '0';
   archived[ 1 ] = '\0';

   nfse_append_field( result, sizeof( result ), subject, TRUE );
   nfse_append_field( result, sizeof( result ), issuer, TRUE );
   nfse_append_field( result, sizeof( result ), validFrom, TRUE );
   nfse_append_field( result, sizeof( result ), validTo, TRUE );
   nfse_append_field( result, sizeof( result ), thumb, TRUE );
   nfse_append_field( result, sizeof( result ), serial, TRUE );
   nfse_append_field( result, sizeof( result ), version, TRUE );
   nfse_append_field( result, sizeof( result ), archived, FALSE );

   hb_retc( result );

   CertFreeCertificateContext( pCert );
   CertCloseStore( hPfxStore, 0 );
}

HB_FUNC( ASSINARRPSSPNATIVE )
{
   const char * serialParam = hb_parc( 1 );
   const BYTE * textParam   = ( const BYTE * ) hb_parc( 2 );
   DWORD textLen            = ( DWORD ) hb_parclen( 2 );
   char serialBusca[ 128 ];
   HCERTSTORE hStore = NULL;
   PCCERT_CONTEXT pCert = NULL;
   PCCERT_CONTEXT pFound = NULL;
   HCRYPTPROV hKey = 0;
   DWORD dwKeySpec = 0;
   BOOL mustFreeKey = FALSE;
   HCRYPTHASH hHash = 0;
   BYTE * sig = NULL;
   DWORD sigLen = 0;
   char * base64 = NULL;
   DWORD base64Len = 0;
   DWORD i;

   if( ! serialParam || ! *serialParam || ! textParam )
   {
      hb_retc( "ERRO_ASSINATURA_RPS: parametros invalidos." );
      return;
   }

   nfse_normalize_serial( serialParam, serialBusca, sizeof( serialBusca ) );

   hStore = CertOpenStore( CERT_STORE_PROV_SYSTEM_A, 0, 0,
                           CERT_SYSTEM_STORE_CURRENT_USER | CERT_STORE_READONLY_FLAG, "MY" );
   if( ! hStore )
   {
      nfse_return_last_error( "ERRO_ASSINATURA_RPS: nao foi possivel abrir o repositorio MY." );
      return;
   }

   while( ( pCert = CertEnumCertificatesInStore( hStore, pCert ) ) != NULL )
   {
      DWORD cbSerial = pCert->pCertInfo->SerialNumber.cbData;
      char serialRev[ 256 ];
      char serialDir[ 256 ];

      if( cbSerial * 2 + 1 > sizeof( serialRev ) )
         continue;

      nfse_hex_from_blob_reversed( pCert->pCertInfo->SerialNumber.pbData, cbSerial, serialRev );
      nfse_hex_from_blob_direct( pCert->pCertInfo->SerialNumber.pbData, cbSerial, serialDir );

      if( strcmp( serialBusca, serialRev ) == 0 || strcmp( serialBusca, serialDir ) == 0 )
      {
         pFound = CertDuplicateCertificateContext( pCert );
         break;
      }
   }

   if( ! pFound )
   {
      CertCloseStore( hStore, 0 );
      hb_retc( "ERRO_ASSINATURA_RPS: certificado nao encontrado pelo serial." );
      return;
   }

   if( ! CryptAcquireCertificatePrivateKey( pFound, 0, NULL, &hKey, &dwKeySpec, &mustFreeKey ) )
   {
      CertFreeCertificateContext( pFound );
      CertCloseStore( hStore, 0 );
      nfse_return_last_error( "ERRO_ASSINATURA_RPS: nao foi possivel obter a chave privada." );
      return;
   }

   if( dwKeySpec == CERT_NCRYPT_KEY_SPEC )
   {
      CertFreeCertificateContext( pFound );
      CertCloseStore( hStore, 0 );
      hb_retc( "ERRO_ASSINATURA_RPS: certificado CNG/KSP nao suportado via CryptoAPI legado." );
      return;
   }

   if( ! CryptCreateHash( ( HCRYPTPROV ) hKey, CALG_SHA1, 0, 0, &hHash ) )
   {
      if( mustFreeKey ) CryptReleaseContext( ( HCRYPTPROV ) hKey, 0 );
      CertFreeCertificateContext( pFound );
      CertCloseStore( hStore, 0 );
      nfse_return_last_error( "ERRO_ASSINATURA_RPS: CryptCreateHash falhou." );
      return;
   }

   if( ! CryptHashData( hHash, textParam, textLen, 0 ) )
   {
      CryptDestroyHash( hHash );
      if( mustFreeKey ) CryptReleaseContext( ( HCRYPTPROV ) hKey, 0 );
      CertFreeCertificateContext( pFound );
      CertCloseStore( hStore, 0 );
      nfse_return_last_error( "ERRO_ASSINATURA_RPS: CryptHashData falhou." );
      return;
   }

   if( ! CryptSignHashA( hHash, dwKeySpec, NULL, 0, NULL, &sigLen ) )
   {
      CryptDestroyHash( hHash );
      if( mustFreeKey ) CryptReleaseContext( ( HCRYPTPROV ) hKey, 0 );
      CertFreeCertificateContext( pFound );
      CertCloseStore( hStore, 0 );
      nfse_return_last_error( "ERRO_ASSINATURA_RPS: CryptSignHash tamanho falhou." );
      return;
   }

   sig = ( BYTE * ) hb_xgrab( sigLen );
   if( ! CryptSignHashA( hHash, dwKeySpec, NULL, 0, sig, &sigLen ) )
   {
      hb_xfree( sig );
      CryptDestroyHash( hHash );
      if( mustFreeKey ) CryptReleaseContext( ( HCRYPTPROV ) hKey, 0 );
      CertFreeCertificateContext( pFound );
      CertCloseStore( hStore, 0 );
      nfse_return_last_error( "ERRO_ASSINATURA_RPS: CryptSignHash falhou." );
      return;
   }

   /* CryptoAPI retorna assinatura RSA little-endian; .NET RSAPKCS1 retorna big-endian. */
   for( i = 0; i < sigLen / 2; ++i )
   {
      BYTE tmp = sig[ i ];
      sig[ i ] = sig[ sigLen - 1 - i ];
      sig[ sigLen - 1 - i ] = tmp;
   }

   if( ! CryptBinaryToStringA( sig, sigLen, CRYPT_STRING_BASE64 | CRYPT_STRING_NOCRLF, NULL, &base64Len ) )
   {
      hb_xfree( sig );
      CryptDestroyHash( hHash );
      if( mustFreeKey ) CryptReleaseContext( ( HCRYPTPROV ) hKey, 0 );
      CertFreeCertificateContext( pFound );
      CertCloseStore( hStore, 0 );
      nfse_return_last_error( "ERRO_ASSINATURA_RPS: CryptBinaryToString tamanho falhou." );
      return;
   }

   base64 = ( char * ) hb_xgrab( base64Len + 1 );
   if( ! CryptBinaryToStringA( sig, sigLen, CRYPT_STRING_BASE64 | CRYPT_STRING_NOCRLF, base64, &base64Len ) )
   {
      hb_xfree( base64 );
      hb_xfree( sig );
      CryptDestroyHash( hHash );
      if( mustFreeKey ) CryptReleaseContext( ( HCRYPTPROV ) hKey, 0 );
      CertFreeCertificateContext( pFound );
      CertCloseStore( hStore, 0 );
      nfse_return_last_error( "ERRO_ASSINATURA_RPS: CryptBinaryToString falhou." );
      return;
   }

   hb_retc( base64 );

   hb_xfree( base64 );
   hb_xfree( sig );
   CryptDestroyHash( hHash );
   if( mustFreeKey ) CryptReleaseContext( ( HCRYPTPROV ) hKey, 0 );
   CertFreeCertificateContext( pFound );
   CertCloseStore( hStore, 0 );
}

static void cert_upper_copy( const char * src, char * dst, size_t dstLen )
{
   size_t i = 0;
   if( ! dst || dstLen == 0 ) return;
   if( ! src ) { dst[ 0 ] = '\0'; return; }
   while( src[ i ] && i + 1 < dstLen )
   {
      dst[ i ] = ( char ) CharUpperA( ( LPSTR ) ( ULONG_PTR ) ( unsigned char ) src[ i ] );
      ++i;
   }
   dst[ i ] = '\0';
}

HB_FUNC( BUSCARCERTIFICADONATIVE )
{
   const char * nomeBusca = hb_parc( 1 );
   char nomeBuscaUpper[ 512 ];
   HCERTSTORE hStore = NULL;
   PCCERT_CONTEXT pCert = NULL;
   char subject[ 1024 ];
   char subjectUpper[ 1024 ];
   char issuer[ 1024 ];
   char validFrom[ 16 ];
   char validTo[ 16 ];
   char thumb[ 128 ];
   char serial[ 256 ];
   char version[ 16 ];
   char archived[ 2 ];
   BYTE hash[ 64 ];
   DWORD hashLen = sizeof( hash );
   DWORD needed = 0;
   char result[ 4096 ];
   BOOL achou = FALSE;

   if( ! nomeBusca || ! *nomeBusca )
   {
      hb_retc( "" );
      return;
   }

   cert_upper_copy( nomeBusca, nomeBuscaUpper, sizeof( nomeBuscaUpper ) );

   hStore = CertOpenStore( CERT_STORE_PROV_SYSTEM_A, 0, 0,
                           CERT_SYSTEM_STORE_CURRENT_USER | CERT_STORE_READONLY_FLAG, "MY" );
   if( ! hStore )
   {
      nfse_return_last_error( "ERRO_CERTIFICADO: nao foi possivel abrir o repositorio MY." );
      return;
   }

   while( ( pCert = CertEnumCertificatesInStore( hStore, pCert ) ) != NULL )
   {
      subject[ 0 ] = '\0';
      CertNameToStrA( X509_ASN_ENCODING | PKCS_7_ASN_ENCODING,
                      &pCert->pCertInfo->Subject,
                      CERT_X500_NAME_STR | CERT_NAME_STR_REVERSE_FLAG,
                      subject, sizeof( subject ) );

      cert_upper_copy( subject, subjectUpper, sizeof( subjectUpper ) );

      if( strstr( subjectUpper, nomeBuscaUpper ) != NULL )
      {
         issuer[ 0 ] = validFrom[ 0 ] = validTo[ 0 ] = '\0';
         thumb[ 0 ] = serial[ 0 ] = version[ 0 ] = archived[ 0 ] = result[ 0 ] = '\0';
         hashLen = sizeof( hash );

         CertNameToStrA( X509_ASN_ENCODING | PKCS_7_ASN_ENCODING,
                         &pCert->pCertInfo->Issuer,
                         CERT_X500_NAME_STR | CERT_NAME_STR_REVERSE_FLAG,
                         issuer, sizeof( issuer ) );

         nfse_filetime_to_yyyymmdd( &pCert->pCertInfo->NotBefore, validFrom );
         nfse_filetime_to_yyyymmdd( &pCert->pCertInfo->NotAfter, validTo );

         if( CertGetCertificateContextProperty( pCert, CERT_HASH_PROP_ID, hash, &hashLen ) )
            nfse_hex_from_blob_direct( hash, hashLen, thumb );

         nfse_hex_from_blob_reversed( pCert->pCertInfo->SerialNumber.pbData,
                                      pCert->pCertInfo->SerialNumber.cbData,
                                      serial );

         wsprintfA( version, "%lu", pCert->pCertInfo->dwVersion + 1 );

         needed = 0;
         archived[ 0 ] = CertGetCertificateContextProperty( pCert, CERT_ARCHIVED_PROP_ID, NULL, &needed ) ? '1' : '0';
         archived[ 1 ] = '\0';

         nfse_append_field( result, sizeof( result ), subject, TRUE );
         nfse_append_field( result, sizeof( result ), issuer, TRUE );
         nfse_append_field( result, sizeof( result ), validFrom, TRUE );
         nfse_append_field( result, sizeof( result ), validTo, TRUE );
         nfse_append_field( result, sizeof( result ), thumb, TRUE );
         nfse_append_field( result, sizeof( result ), serial, TRUE );
         nfse_append_field( result, sizeof( result ), version, TRUE );
         nfse_append_field( result, sizeof( result ), archived, FALSE );

         achou = TRUE;
         break;
      }
   }

   if( pCert )
      CertFreeCertificateContext( pCert );

   CertCloseStore( hStore, 0 );

   if( achou )
      hb_retc( result );
   else
      hb_retc( "" );
}

#pragma ENDDUMP

