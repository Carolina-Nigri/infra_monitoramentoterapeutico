# Inicialização

Para iniciar o projeto, é necessário possuir uma conta na Microsoft Azure com os créditos disponibilizados pela PUC.

---

## 🔧 Pré-requisitos

Antes de executar o projeto, é necessário instalar as seguintes ferramentas:

- [Azure CLI](https://learn.microsoft.com/en-us/cli/azure/install-azure-cli-windows?view=azure-cli-latest&pivots=winget)  
- [Azure Storage Explorer](https://azure.microsoft.com/en-us/products/storage/storage-explorer#Download-4)  
- [Terraform](https://developer.hashicorp.com/terraform/install)  

Essas ferramentas permitem:

- Autenticação na Azure (CLI)
- Visualização dos dados (Storage Explorer)
- Provisionamento da infraestrutura (Terraform)

---

## 📄 Explicação dos arquivos Terraform

### 🔧 `main.tf`

Arquivo principal onde é definida toda a infraestrutura na Microsoft Azure.

Nele são criados os seguintes recursos:

- Grupo de Recursos (Resource Group)
- Conta de Armazenamento (Storage Account) e tabelas (Table Storage)
- Serviço de Aplicativo (App Service) para o backend
- Aplicativo Web Estático (Static Web App) para o frontend
- Cofre de chaves (Key Vault) para gerenciamento de segredos
- Application Insights para monitoramento e logs

Além disso, o arquivo também:

- Cria e armazena segredos no Key Vault (connection strings, JWT, etc.)
- Configura o backend para consumir esses segredos com segurança
- Provisiona as tabelas necessárias para a aplicação

---

### ⚙️ `variables.tf`

Arquivo responsável por declarar as variáveis utilizadas na infraestrutura, permitindo configuração sem alteração direta do código principal.

---

### 📦 `terraform.tfvars`

Arquivo onde são definidos os valores das variáveis.

⚠️ **Importante:**  
É recomendado **não alterar os nomes dentro de `var.names`**, pois eles são utilizados na configuração da pipeline e podem impactar o processo de deploy.

---

### 📤 `outputs.tf`

Arquivo responsável por expor informações úteis após a criação da infraestrutura, como URLs e identificadores dos recursos.

---

## 🚀 Execução do Terraform

Após instalar as ferramentas, siga os passos abaixo para provisionar a infraestrutura:

### 1. Login na Azure

No terminal, execute:

```bash
az login
```

### 2. Registrar Namespaces na Assinatura Azure

Antes de criar a infraestrutura, é necessário registrar os namespaces que serão utilizados. No terminal, execute:

```bash
az provider register --namespace Microsoft.KeyVault
az provider register --namespace Microsoft.Web
az provider register --namespace Microsoft.Storage
az provider register --namespace microsoft.insights
az provider register --namespace microsoft.operationalinsights
```

Esses comandos habilitam os serviços necessários (Storage, Insights, Key Vault e Web) na sua assinatura Azure. O registro pode levar alguns minutos.

### 3. Inicializar o Terraform
Acesse a pasta onde está o arquivo main.tf e execute:
```bash
terraform init
```

### 4. Validar o plano de execução
```bash
terraform plan
```
Se não houver erros, significa que a configuração está válida.

### 5. Aplicar a infraestrutura
```bash
terraform apply
```
Confirme a execução quando solicitado.

Após esse processo, todos os recursos serão criados automaticamente na Azure.

## 📚 Configuração das Libraries (Variable Groups) no Azure DevOps

Antes de configurar pipelines no Azure DevOps, é necessário criar as **Libraries (Variable Groups)** que serão utilizadas pelas aplicações frontend e backend.

---

# 🏗️ Criação de um Projeto no Azure DevOps

Para gerenciar o código e configurar pipelines de deploy, é necessário criar um projeto no Azure DevOps.

---

## 🛠️ Passo a passo

### 1. Acessar o Azure DevOps

Acesse:

https://dev.azure.com

Faça login com a mesma conta utilizada na Microsoft Azure.

---

### 2. Criar uma organização (caso ainda não tenha)

- Clique em **New organization**
- Defina um nome (ex: `sistemaFullStack`)
- Escolha a região
- Conclua a criação

> ⚠️ Esse passo é necessário apenas uma vez.

---

### 3. Criar um projeto

Dentro da organização:

1. Clique em **New Project**
2. Defina:
   - **Project name**: nome do seu projeto (ex: `Sistema Full-Stack`)
   - **Visibility**: Private
3. Clique em **Create**

---

## 📦 Estrutura do projeto

Após a criação, você terá acesso às principais funcionalidades:

- **Repos** → onde ficam os códigos (frontend e backend)
- **Pipelines** → onde serão criadas as pipelines de build e deploy
- **Library** → onde ficam as variáveis (Variable Groups)


---

## 🛠️ Como criar uma Library

No Azure DevOps:

1. Acesse seu projeto
2. Vá em **Pipelines**
3. Clique em **Library**
4. Clique em **+ Variable group**
5. Dê um nome para a Library
6. Adicione as variáveis necessárias
7. Clique em **Save**

---

## 🔙 Library do Backend

**Nome:**
`api-monitoramentoterapeutico`


**Variáveis:**

- `AppConfiguration.BackEndUrl`  
  → URL do backend (App Service)

- `AppConfiguration.FrontEndUrl`  
  → URL do frontend (Static Web App)

### 🔍 Como obter as URLs

1. Acesse o portal da Microsoft Azure
2. Vá até o **Resource Group** criado pelo Terraform
3. Selecione:
   - App Service (backend)
   - Static Web App (frontend)
4. Copie o valor exibido no campo **URL**

---

## 🌐 Library do Frontend

**Nome:**
`azure-static-web-apps-brave-sky-09a54690f-variable-group`


> ⚠️ Esse nome foi gerado automaticamente pelo Azure Static Web Apps por isso ficou estranho.

---

**Variáveis:**

- `VITE_API_URL`  
  → URL do backend (App Service)

- `VITE_APPINSIGHTS_CONNECTION_STRING`  
  → Connection string do Application Insights

### 🔍 Como obter a connection string

1. Acesse o Application Insights no portal da Microsoft Azure
2. Na tela inicial, copie o campo:
`Connection String` ou `Cadeia de Conexão`
---

## 📦 Repositórios no Azure DevOps

Para que a pipeline funcione corretamente, é necessário adicionar os repositórios manualmente.

### Passos:

1. Acesse o Azure DevOps
2. Vá na aba **Repos**
3. Clique em **Import repository** ou **New repository**
4. Adicione:
- Repositório do backend
- Repositório do frontend

---

## 🚀 Execução da Pipeline

Para executar a pipeline, basta acessar o Azure DevOps, entrar na aba “Pipelines” e selecionar a pipeline do projeto. Em seguida, clique em “Run pipeline” para iniciar a execução.

Na primeira vez que a pipeline for executada, é comum que ela não tenha permissão para acessar os recursos da Azure (como App Service, Storage e Key Vault). Nesse caso, a própria execução da pipeline irá retornar uma mensagem de erro indicando a necessidade de autorização. Esse erro normalmente já vem acompanhado de um fluxo de solicitação, onde o usuário deve requisitar o acesso aos recursos da assinatura.

Essa solicitação não é imediata e pode levar algum tempo para ser aprovada, pois depende da validação da própria Azure. Enquanto a permissão não for liberada, a pipeline não conseguirá prosseguir com o deploy.

Após a aprovação, basta executar a pipeline novamente, e ela passará a funcionar normalmente, realizando o build e o deploy da aplicação nos recursos da Azure.