<%@ page contentType="text/html;charset=UTF-8" language="java"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt"%>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions"%>

<html lang="pt-br">
<head>
    <!-- Required meta tags -->
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">

    <!-- Bootstrap CSS -->
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css">
    
    <!-- Bootstrap Icons -->
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.1/font/bootstrap-icons.css">

    <!-- Favicon (corrigido type="image/x-icon") -->
    <link rel="shortcut icon" href="<%=request.getContextPath()%>/desenho/logo.png" type="image/x-icon">
    
    <title>${h_titulo_web}</title>
    <script src="https://unpkg.com/pdf-lib@1.17.1/dist/pdf-lib.min.js"></script>

    <!-- Estilos personalizados para refinamento visual -->
      <style>
        * {
            box-sizing: border-box;
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
        }

        /* ===== CORREÇÃO 1: body sem flex, fluxo normal, fundo claro igual imagem 1 ===== */
        body {
            background: #f4f6f9;
            min-height: 100vh;
            margin: 0;
            padding: 0;
        }

        /* ===== CORREÇÃO 2: renomear .container para .unir-card
           (senão sobrescreve o .container do Bootstrap usado no cabeçalho/menu) ===== */
        .unir-card {
            background: white;
            border-radius: 15px;
            padding: 40px;
            box-shadow: 0 10px 30px rgba(0, 0, 0, 0.1);
            max-width: 700px;
            width: calc(100% - 40px);
            margin: 40px auto 60px; /* centraliza embaixo do menu */
        }

        h1 {
            color: #333;
            text-align: center;
            margin-bottom: 10px;
            font-size: 2em;
        }

        .subtitle {
            text-align: center;
            color: #666;
            margin-bottom: 30px;
        }

        .btn-buscar {
            display: block;
            width: 100%;
            padding: 15px;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
            border: none;
            border-radius: 8px;
            font-size: 1.1em;
            font-weight: bold;
            cursor: pointer;
            transition: transform 0.2s, box-shadow 0.2s;
            margin-bottom: 20px;
        }

        .btn-buscar:hover {
            transform: translateY(-2px);
            box-shadow: 0 5px 15px rgba(102, 126, 234, 0.4);
        }

        #fileInput { display: none; }

        .lista-arquivos {
            background: #f8f9fa;
            border-radius: 8px;
            padding: 15px;
            min-height: 100px;
            margin-bottom: 20px;
            border: 2px dashed #ddd;
        }

        .lista-arquivos h3 {
            color: #555;
            margin-bottom: 10px;
            font-size: 1em;
        }

        .arquivo-item {
            background: white;
            padding: 10px 15px;
            margin-bottom: 8px;
            border-radius: 6px;
            display: flex;
            justify-content: space-between;
            align-items: center;
            box-shadow: 0 2px 5px rgba(0, 0, 0, 0.05);
            border-left: 4px solid #667eea;
        }

        .arquivo-info {
            flex: 1;
            display: flex;
            align-items: center;
            gap: 10px;
            min-width: 0;
        }

        .arquivo-numero {
            background: #667eea;
            color: white;
            width: 25px;
            height: 25px;
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 0.8em;
            font-weight: bold;
            flex-shrink: 0;
        }

        .arquivo-nome {
            color: #333;
            font-size: 0.95em;
            overflow: hidden;
            text-overflow: ellipsis;
            white-space: nowrap;
        }

        .arquivo-tamanho {
            color: #888;
            font-size: 0.8em;
            margin-left: 10px;
            flex-shrink: 0;
        }

        .btn-remover {
            background: #ff4757;
            color: white;
            border: none;
            width: 28px;
            height: 28px;
            border-radius: 50%;
            cursor: pointer;
            font-size: 1em;
            display: flex;
            align-items: center;
            justify-content: center;
            transition: background 0.2s;
            flex-shrink: 0;
        }

        .btn-remover:hover { background: #e84141; }

        .vazio {
            text-align: center;
            color: #999;
            padding: 20px;
            font-style: italic;
        }

        .btn-unir {
            display: block;
            width: 100%;
            padding: 15px;
            background: linear-gradient(135deg, #11998e 0%, #38ef7d 100%);
            color: white;
            border: none;
            border-radius: 8px;
            font-size: 1.1em;
            font-weight: bold;
            cursor: pointer;
            transition: transform 0.2s, box-shadow 0.2s;
        }

        .btn-unir:hover:not(:disabled) {
            transform: translateY(-2px);
            box-shadow: 0 5px 15px rgba(17, 153, 142, 0.4);
        }

        .btn-unir:disabled {
            background: #ccc;
            cursor: not-allowed;
        }

        .status {
            margin-top: 15px;
            padding: 12px;
            border-radius: 6px;
            text-align: center;
            display: none;
        }

        .status.sucesso    { background: #d4edda; color: #155724; display: block; }
        .status.erro        { background: #f8d7da; color: #721c24; display: block; }
        .status.processando { background: #fff3cd; color: #856404; display: block; }
    </style>
       <style>
        body {
            background-color: #f4f6f9;
        }
        .card-upload {
            border: none;
            border-radius: 12px;
            overflow: hidden;
        }
        .card-header {
            border-bottom: none;
        }
        .form-control:focus {
            border-color: #0d6efd;
            box-shadow: 0 0 0 0.25rem rgba(13, 110, 253, 0.15);
        }
        .btn-upload {
            padding: 12px;
            font-weight: 600;
            letter-spacing: 0.5px;
        }
    </style>
</head>
<body>

  <%@ include file="/00_controle/00_sistema/Layout/cabecalho.jsp" %>

    <!-- Variáveis de sessão mantidas conforme original -->
    <c:set scope="session" var="aces_cad_sis" value="${sessionScope.aces_cad_sis}" />
    <c:set scope="session" var="aces_cad_clin" value="${sessionScope.aces_cad_clin}" />
    <c:set scope="session" var="aces_cad_forn" value="${sessionScope.aces_cad_forn}" />
    <c:set scope="session" var="aces_cad_prod" value="${sessionScope.aces_cad_prod}" />
    <c:set scope="session" var="aces_cad_serv" value="${sessionScope.aces_cad_serv}" />
    <c:set scope="session" var="cons_true" value="${sessionScope.cons_true}" />
    <c:set scope="session" var="insc_ocult" value="${sessionScope.insc_ocult}" />
    <c:set scope="session" var="tab_dom_ocult" value="${sessionScope.tab_dom_ocult}" />
    <c:set scope="session" var="tab_cont_ocult" value="${sessionScope.tab_cont_ocult}" />
    <c:set scope="session" var="ocul_excluir" value="${sessionScope.ocul_excluir}" />
    <c:set scope="session" var="naoexitedado" value="${sessionScope.naoexitedado}" />
    <c:set scope="session" var="list_cons_ocult" value="${sessionScope.list_cons_ocult}" />
    <c:set scope="session" var="aces_dev" value="${sessionScope.aces_dev}" />
  

    <!-- Conteúdo Principal -->
  
 <div class="container">
        <h1>📄 Unir PDFs</h1>
        <p class="subtitle">Selecione vários arquivos PDF para uni-los em um único documento</p>

        <input type="file" id="fileInput" accept="application/pdf" multiple>
        <button class="btn-buscar" onclick="document.getElementById('fileInput').click()">
            🔍 Buscar Arquivos PDF
        </button>

        <div class="lista-arquivos" id="listaArquivos">
            <h3>Arquivos selecionados:</h3>
            <div id="listaConteudo">
                <div class="vazio">Nenhum arquivo selecionado</div>
            </div>
        </div>

        <button class="btn-unir" id="btnUnir" disabled onclick="unirPDFs()">
            🔗 Unir PDFs
        </button>

        <div class="status" id="status"></div>
    </div>

   <script>
    const { PDFDocument } = PDFLib;
    let arquivosSelecionados = [];

    // Quando o usuário selecionar arquivos
    document.getElementById('fileInput').addEventListener('change', function(e) {
        const novosArquivos = Array.from(e.target.files);
        
        // Adicionar apenas PDFs
        novosArquivos.forEach(arquivo => {
            if (arquivo.type === 'application/pdf') {
                arquivosSelecionados.push(arquivo);
            }
        });

        atualizarLista();
        // Limpar o input para permitir selecionar os mesmos arquivos novamente
        e.target.value = '';
    });

    function atualizarLista() {
        const lista = document.getElementById('listaConteudo');
        const btnUnir = document.getElementById('btnUnir');

        if (arquivosSelecionados.length === 0) {
            lista.innerHTML = '<div class="vazio">Nenhum arquivo selecionado</div>';
            btnUnir.disabled = true;
            return;
        }

        btnUnir.disabled = false;
        lista.innerHTML = '';

        arquivosSelecionados.forEach((arquivo, index) => {
            const item = document.createElement('div');
            item.className = 'arquivo-item';
            item.innerHTML = `
                <div class="arquivo-info">
                    <div class="arquivo-numero">${index + 1}</div>
                    <span class="arquivo-nome" title="${arquivo.name}">${arquivo.name}</span>
                    <span class="arquivo-tamanho">\${formatarTamanho(arquivo.size)}</span>
                </div>
                <button class="btn-remover" onclick="removerArquivo(${index})" title="Remover">✕</button>
            `;
            lista.appendChild(item);
        });
    }

    function removerArquivo(index) {
        arquivosSelecionados.splice(index, 1);
        atualizarLista();
    }

    function formatarTamanho(bytes) {
        if (bytes < 1024) return bytes + ' B';
        if (bytes < 1024 * 1024) return (bytes / 1024).toFixed(1) + ' KB';
        return (bytes / (1024 * 1024)).toFixed(2) + ' MB';
    }

    async function unirPDFs() {
        if (arquivosSelecionados.length < 2) {
            mostrarStatus('Selecione pelo menos 2 arquivos PDF!', 'erro');
            return;
        }

        const status = document.getElementById('status');
        mostrarStatus('Processando... Aguarde...', 'processando');

        try {
            // Criar novo documento PDF
            const pdfFinal = await PDFDocument.create();

            // Iterar sobre cada arquivo selecionado
            for (let i = 0; i < arquivosSelecionados.length; i++) {
                const arquivo = arquivosSelecionados[i];
                mostrarStatus(`Processando ${i + 1}/${arquivosSelecionados.length}: ${arquivo.name}`, 'processando');

                // Ler os bytes do arquivo
                const arrayBuffer = await arquivo.arrayBuffer();
                
                // Carregar o PDF
                const pdf = await PDFDocument.load(arrayBuffer);
                
                // Copiar todas as páginas
                const paginas = await pdfFinal.copyPages(pdf, pdf.getPageIndices());
                
                // Adicionar as páginas ao PDF final
                paginas.forEach(pagina => pdfFinal.addPage(pagina));
            }

            // Salvar o PDF unido
            mostrarStatus('Gerando arquivo final...', 'processando');
            const pdfBytes = await pdfFinal.save();

            // Fazer download do arquivo
            const blob = new Blob([pdfBytes], { type: 'application/pdf' });
            const url = URL.createObjectURL(blob);
            const link = document.createElement('a');
            link.href = url;
            link.download = 'pdf_unido.pdf';
            document.body.appendChild(link);
            link.click();
            document.body.removeChild(link);
            URL.revokeObjectURL(url);

            mostrarStatus('✅ PDFs unidos com sucesso! O download foi iniciado.', 'sucesso');
        } catch (erro) {
            console.error(erro);
            mostrarStatus('❌ Erro ao unir PDFs: ' + erro.message, 'erro');
        }
    }

    function mostrarStatus(mensagem, tipo) {
        const status = document.getElementById('status');
        status.textContent = mensagem;
        status.className = 'status ' + tipo;
    }
</script>
    <!-- Scripts -->
    <!-- jQuery (mantido caso o cabeçalho ou outros scripts dependam dele, removida a duplicidade) -->
    <script src="https://code.jquery.com/jquery-3.7.1.min.js" crossorigin="anonymous"></script>
    
    <!-- Bootstrap Bundle JS (Já inclui o Popper.js, tornando a chamada separada desnecessária) -->
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/js/bootstrap.bundle.min.js"></script>

  

</body>
</html>