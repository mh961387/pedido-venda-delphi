# 📦 Sistema de Pedido de Venda (Delphi VCL)

## 📌 Descrição

Este projeto é um sistema de **Pedido de Venda** desenvolvido em **Delphi (VCL)** utilizando **FireDAC** para acesso a banco de dados.

O sistema permite realizar operações completas de:

* Cadastro e seleção de clientes
* Consulta de produtos
* Inclusão, edição e remoção de itens no pedido
* Cálculo automático de totais
* Persistência dos dados no banco (inserção, edição e exclusão)

---

## 🏗️ Arquitetura

O projeto segue uma organização em camadas:

### 🔹 Entidades (Models)

* `TCliente`
* `TProduto`
* `TPedido`
* `TItemPedido`

### 🔹 DAO (Data Access Object)

Responsáveis pelo acesso ao banco de dados:

* `TClienteDAO`
* `TProdutoDAO`
* `TPedidoDAO`

### 🔹 Camada de Interface (VCL)

* `frmPedidoVenda` (formulário principal)

---

## ⚙️ Funcionalidades

### 👤 Cliente

* Buscar por **ID**
* Buscar por **Nome**
* Seleção via lista

### 📦 Produto

* Busca por código
* Exibição automática de:

  * Descrição
  * Valor unitário

### 🧾 Pedido

* Adicionar itens
* Editar itens (duplo clique)
* Remover itens (tecla DELETE)
* Cálculo automático do total
* Salvar pedido (inserção e atualização)
* Carregar pedido existente
* Excluir pedido

---

## 🧮 Regras de Negócio

* Não é permitido adicionar item sem produto
* Quantidade deve ser maior que zero
* Pedido deve possuir cliente para ser salvo
* Total do item = Quantidade × Valor Unitário
* Total do pedido = Soma dos itens

---

## 🗄️ Banco de Dados

O sistema utiliza:

* FireDAC para conexão
* Transações com:

  * `Commit`
  * `Rollback`

### Operações implementadas:

* Inserção de pedido
* Atualização de pedido
* Exclusão de pedido
* Consulta por ID
* Consulta com JOIN (pedido + itens + produto)

---

## 🖥️ Interface

### Componentes principais:

* `TEdit` (dados de cliente e produto)
* `TStringGrid` (itens do pedido)
* `TCurrencyEdit` (valores monetários)
* `TSpeedButton` (ações)

### Grid de Produtos:

| Código | Produto | Qtd | Vlr Unit | Total |
| ------ | ------- | --- | -------- | ----- |

---

## 🔄 Fluxo de Uso

1. Informar ou buscar cliente
2. Informar produto
3. Definir quantidade
4. Adicionar item ao pedido
5. Repetir para múltiplos itens
6. Salvar pedido

---

## 🚀 Como Executar

1. Abrir o projeto no Delphi
2. Configurar conexão com banco de dados (`udmConexao`)
3. Compilar o projeto
4. Executar o formulário principal

---

## 🧹 Melhorias Futuras

* Implementação de padrão MVC
* Relatórios (PDF)
* Validações centralizadas
* Paginação de pedidos
* Interface mais moderna
* Controle de estoque
* Logs de operações

---

## ⚠️ Observações

* O sistema utiliza gerenciamento manual de memória (`FreeAndNil`)
* Uso de `Objects` no `StringGrid` para armazenar referências de itens
* Transações são essenciais para integridade dos dados

---

## 👨‍💻 Autor

Projeto desenvolvido para fins de estudo e prática com:

* Delphi VCL
* FireDAC
* Arquitetura em camadas

---

## 📄 Licença

Uso livre para estudos e aprimoramento.
