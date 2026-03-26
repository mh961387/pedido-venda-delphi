unit frmPedidoVenda;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.StdCtrls, Vcl.Buttons, uClienteDAO,
  FireDAC.Stan.Intf, FireDAC.Stan.Option, FireDAC.Stan.Param,
  FireDAC.Stan.Error, FireDAC.DatS, FireDAC.Phys.Intf, FireDAC.DApt.Intf,
  FireDAC.Stan.Async, FireDAC.DApt, Data.DB, FireDAC.Comp.DataSet,
  FireDAC.Comp.Client, uCliente, uProduto, uProdutoDAO, Vcl.Mask, RxToolEdit,
  RxCurrEdit, Vcl.ExtCtrls, Vcl.Grids, uPedido, uItemPedido, udmConexao, uPedidoDAO;

type
  TFrmPedido = class(TForm)
    edtNomeCliente: TEdit;
    edtIdCliente: TEdit;
    sbtnBuscarCliente: TSpeedButton;
    gbCliente: TGroupBox;
    gbProduto: TGroupBox;
    sbtnBuscarProduto: TSpeedButton;
    edtCodigoProduto: TEdit;
    edtDescricaoProduto: TEdit;
    lstClientes: TListBox;
    crncyValorUnit: TCurrencyEdit;
    Label1: TLabel;
    btnAdicionar: TSpeedButton;
    Label2: TLabel;
    Label3: TLabel;
    Label4: TLabel;
    pnlRodape: TPanel;
    StringGridProd: TStringGrid;
    Label5: TLabel;
    crncyValorTotal: TCurrencyEdit;
    sbtnSalvarPedido: TSpeedButton;
    edtQuantidade: TEdit;
    SpeedButton2: TSpeedButton;
    sbtnEditarPedido: TSpeedButton;
    sbtnExcluirPedido: TSpeedButton;
    pnlBotaoFechar: TPanel;
    sbtnFechar: TSpeedButton;
    procedure lstClientesClick(Sender: TObject);
    procedure sbtnBuscarClienteClick(Sender: TObject);
    procedure edtNomeClienteKeyDown(Sender: TObject; var Key: Word;
      Shift: TShiftState);
    procedure sbtnBuscarProdutoClick(Sender: TObject);
    procedure edtCodigoProdutoKeyDown(Sender: TObject; var Key: Word;
      Shift: TShiftState);
    procedure edtIdClienteKeyDown(Sender: TObject; var Key: Word;
      Shift: TShiftState);
    procedure FormCreate(Sender: TObject);
    procedure btnAdicionarClick(Sender: TObject);
    procedure StringGridProdDblClick(Sender: TObject);
    procedure StringGridProdKeyDown(Sender: TObject; var Key: Word;
      Shift: TShiftState);
    procedure edtQuantidadeKeyDown(Sender: TObject; var Key: Word;
      Shift: TShiftState);
    procedure SpeedButton2Click(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure sbtnSalvarPedidoClick(Sender: TObject);
    procedure edtIdClienteChange(Sender: TObject);
    procedure edtNomeClienteChange(Sender: TObject);
    procedure sbtnEditarPedidoClick(Sender: TObject);
    procedure sbtnExcluirPedidoClick(Sender: TObject);
    procedure sbtnFecharClick(Sender: TObject);
  private
    { Private declarations }
    FCliente: TCliente;
    FProduto: TProduto;
    FPedido: TPedido;
    FItemEditando: TItemPedido;
    FEditando: Boolean;
    procedure SetCliente(ACliente: TCliente);
    procedure BuscarClientePorId;
    procedure BuscarClientePorNome;
    procedure BuscarProdutoPorId;
    procedure SetProduto(AProduto: TProduto);
    procedure AdicionarItem;
    procedure AtualizarGrid(pItem: TItemPedido);
    procedure AtualizarTotal;
    procedure ConfigurarGridProduto;
    procedure AtualizarItem;
    procedure RemoverItemSelecionado;
    procedure LimparTela;
    procedure LimparCliente;
    procedure LimparProduto;
    procedure LimparGrid;
    procedure LimparPedido;
    procedure LimparEstado;
    procedure AtualizarBotoes;
    procedure InformarClientePedido;
    procedure CarregarItensNoGrid(APedido: TPedido);

  public
    { Public declarations }
  end;

var
  FrmPedido: TFrmPedido;

implementation

{$R *.dfm}

procedure TFrmPedido.AdicionarItem;
var
  Item: TItemPedido;
  Quantidade: Double;
begin
  if not Assigned(FProduto) then
    raise Exception.Create('Selecione um produto.');

  if not TryStrToFloat(edtQuantidade.Text, Quantidade) or (Quantidade <= 0) then
    raise Exception.Create('Quantidade inválida.');

  Item := TItemPedido.Create;
  Item.Produto := FProduto.Clone;
  Item.Quantidade := Quantidade;

  FPedido.Itens.Add(Item);

  AtualizarGrid(Item);
  AtualizarTotal;

  LimparProduto;
end;

procedure TFrmPedido.AtualizarBotoes;
var
  TemCliente : Boolean;
begin
  TemCliente  := (Trim(edtNomeCliente.Text) = EmptyStr) and (Trim(edtIdCliente.Text) = EmptyStr);
  sbtnEditarPedido.Visible := TemCliente;
  sbtnExcluirPedido.Visible := TemCliente;
end;

procedure TFrmPedido.AtualizarGrid(pItem: TItemPedido);
var
  Linha: Integer;
begin
  Linha := StringGridProd.RowCount - 1;

  StringGridProd.Objects[0, Linha] := pItem;
  StringGridProd.Cells[0, Linha] := IntToStr(pItem.Produto.Id);
  StringGridProd.Cells[1, Linha] := pItem.Produto.Descricao;
  StringGridProd.Cells[2, Linha] := FloatToStr(pItem.Quantidade);
  StringGridProd.Cells[3, Linha] := FormatFloat('0.00', pItem.Produto.Preco);
  StringGridProd.Cells[4, Linha] := FormatFloat('0.00', pItem.ValorTotal);

  StringGridProd.RowCount := Linha + 2;
end;

procedure TFrmPedido.AtualizarItem;
var
  Quantidade: Double;
  Linha: Integer;
begin
  if not Assigned(FItemEditando) then Exit;

  if not TryStrToFloat(edtQuantidade.Text, Quantidade) or (Quantidade <= 0) then
    raise Exception.Create('Quantidade inválida.');

  FItemEditando.Quantidade := Quantidade;
  FItemEditando.Produto.Preco := crncyValorUnit.Value;

  Linha := StringGridProd.Row;

  StringGridProd.Cells[2, Linha] := FloatToStr(FItemEditando.Quantidade);
  StringGridProd.Cells[3, Linha] := FormatFloat('0.00', FItemEditando.Produto.Preco);
  StringGridProd.Cells[4, Linha] := FormatFloat('0.00', FItemEditando.ValorTotal);

  AtualizarTotal;
  LimparEstado;
  LimparProduto;
end;

procedure TFrmPedido.AtualizarTotal;
begin
  crncyValorTotal.Value := FPedido.ValorTotal;
end;

procedure TFrmPedido.BuscarClientePorId;
var
  DAO: TClienteDAO;
  Cliente: TCliente;
begin
  if Trim(edtIdCliente.Text) = '' then Exit;

  DAO := TClienteDAO.Create;
  try
    Cliente := DAO.BuscarPorId(StrToIntDef(edtIdCliente.Text, 0));

    if Assigned(Cliente) then
      SetCliente(Cliente)
    else
      ShowMessage('Cliente não encontrado.');

  finally
    DAO.Free;
  end;
end;

procedure TFrmPedido.BuscarClientePorNome;
var
  DAO: TClienteDAO;
  Qry: TFDQuery;
begin
  if Trim(edtNomeCliente.Text) = '' then Exit;

  DAO := TClienteDAO.Create;
  try
    Qry := DAO.BuscarPorNome(edtNomeCliente.Text);

    lstClientes.Items.Clear;

    while not Qry.Eof do
    begin
      lstClientes.Items.Add(
        Qry.FieldByName('codigo').AsString + ' - ' +
        Qry.FieldByName('nome').AsString
      );
      Qry.Next;
    end;

    lstClientes.Visible := lstClientes.Items.Count > 0;

  finally
    Qry.Free;
    DAO.Free;
  end;
end;

procedure TFrmPedido.BuscarProdutoPorId;
var
  DAO: TProdutoDAO;
  Produto: TProduto;
begin
  if Trim(edtCodigoProduto.Text) = '' then
    Exit;

  DAO := TProdutoDAO.Create;
  try
    Produto := DAO.BuscarPorId(StrToIntDef(edtCodigoProduto.Text, 0));

    if Assigned(Produto) then
      SetProduto(Produto)
    else
    begin
      ShowMessage('Produto não encontrado.');
      edtDescricaoProduto.Clear;
      if Assigned(FProduto) then
        FreeAndNil(FProduto);
    end;

  finally
    DAO.Free;
  end;
end;

procedure TFrmPedido.CarregarItensNoGrid(APedido: TPedido);
var
  Item: TItemPedido;
  Linha: Integer;
begin
  if not Assigned(APedido) then
    Exit;

  StringGridProd.RowCount := 1;

  Linha := 1;

  for Item in APedido.Itens do
  begin
    StringGridProd.RowCount := StringGridProd.RowCount + 1;
    StringGridProd.Objects[0, Linha] := Item;
    StringGridProd.Cells[0, Linha] := Item.Produto.Id.ToString;
    StringGridProd.Cells[1, Linha] := Item.Produto.Descricao;
    StringGridProd.Cells[2, Linha] := FloatToStr(Item.Quantidade);
    StringGridProd.Cells[3, Linha] := FormatFloat('0.00', Item.Produto.Preco);
    StringGridProd.Cells[4, Linha] := FormatFloat('0.00', Item.ValorTotal);

    Inc(Linha);
  end;
  StringGridProd.RowCount := Linha + 1;

  crncyValorTotal.Value := APedido.ValorTotal;
end;

procedure TFrmPedido.ConfigurarGridProduto;
begin
  StringGridProd.ColCount := 5;
  StringGridProd.RowCount := 2;
  StringGridProd.FixedRows := 1;
  StringGridProd.Options := StringGridProd.Options + [goRowSelect];

  StringGridProd.Cells[0,0] := 'Código';
  StringGridProd.Cells[1,0] := 'Produto';
  StringGridProd.Cells[2,0] := 'Qtd';
  StringGridProd.Cells[3,0] := 'Vlr Unit';
  StringGridProd.Cells[4,0] := 'Total';

  StringGridProd.ColWidths[0] := 120;
  StringGridProd.ColWidths[1] := 400;
  StringGridProd.ColWidths[2] := 60;
  StringGridProd.ColWidths[3] := 90;
  StringGridProd.ColWidths[4] := 90;
end;

procedure TFrmPedido.edtCodigoProdutoKeyDown(Sender: TObject; var Key: Word;
  Shift: TShiftState);
begin
  if Key = VK_RETURN then
    BuscarProdutoPorId;
end;

procedure TFrmPedido.edtIdClienteChange(Sender: TObject);
begin
  AtualizarBotoes;
end;

procedure TFrmPedido.edtIdClienteKeyDown(Sender: TObject; var Key: Word;
  Shift: TShiftState);
begin
  if Key = VK_RETURN then
    sbtnBuscarClienteClick(Sender);
end;

procedure TFrmPedido.edtNomeClienteChange(Sender: TObject);
begin
  AtualizarBotoes;
end;

procedure TFrmPedido.edtNomeClienteKeyDown(Sender: TObject; var Key: Word;
  Shift: TShiftState);
begin
  if Key = VK_RETURN then
    sbtnBuscarClienteClick(Sender);
end;

procedure TFrmPedido.edtQuantidadeKeyDown(Sender: TObject; var Key: Word;
  Shift: TShiftState);
begin
  if Key = VK_RETURN then
    btnAdicionarClick(Sender);
end;

procedure TFrmPedido.FormCreate(Sender: TObject);
begin
  LimparGrid;
  AtualizarBotoes;
  FPedido := TPedido.Create;
end;

procedure TFrmPedido.FormDestroy(Sender: TObject);
begin
  if Assigned(FPedido) then
    FreeAndNil(FPedido);

  if Assigned(FCliente) then
    FreeAndNil(FCliente);

  if Assigned(FProduto) then
    FreeAndNil(FProduto);
end;

procedure TFrmPedido.InformarClientePedido;
begin
  if Assigned(FCliente) then
    FPedido.IdCliente := FCliente.Id;
end;

procedure TFrmPedido.LimparCliente;
begin
  edtIdCliente.Clear;
  edtNomeCliente.Clear;
  lstClientes.Clear;
  lstClientes.Visible := False;

  FreeAndNil(FCliente);
end;

procedure TFrmPedido.LimparEstado;
begin
  FItemEditando := nil;
  FEditando := False;
  btnAdicionar.Caption := 'ADICIONAR';
end;

procedure TFrmPedido.LimparGrid;
var
  i, j: Integer;
begin
  for i := 0 to StringGridProd.ColCount - 1 do
    for j := 0 to StringGridProd.RowCount - 1 do
      StringGridProd.Cells[i, j] := '';

  ConfigurarGridProduto;
end;

procedure TFrmPedido.LimparPedido;
begin
  FreeAndNil(FPedido);
  FPedido := TPedido.Create;

  crncyValorTotal.Value := 0;
end;

procedure TFrmPedido.LimparProduto;
begin
  edtCodigoProduto.Clear;
  edtDescricaoProduto.Clear;
  edtQuantidade.Clear;
  crncyValorUnit.Clear;
  edtCodigoProduto.SetFocus;
  FreeAndNil(FProduto);
end;

procedure TFrmPedido.LimparTela;
begin
  LimparCliente;
  LimparProduto;
  LimparGrid;
  LimparPedido;
  LimparEstado;
  AtualizarBotoes;
  edtIdCliente.SetFocus;
end;

procedure TFrmPedido.lstClientesClick(Sender: TObject);
var
  Id: Integer;
begin
  Id := StrToInt(Copy(lstClientes.Items[lstClientes.ItemIndex], 1,
        Pos(' - ', lstClientes.Items[lstClientes.ItemIndex]) - 1));

  edtIdCliente.Text := Id.ToString;

  BuscarClientePorId;
end;

procedure TFrmPedido.RemoverItemSelecionado;
var
  Linha: Integer;
  Item: TItemPedido;
  i: Integer;
begin
  Linha := StringGridProd.Row;

  if Linha <= 0 then Exit;

  Item := TItemPedido(StringGridProd.Objects[0, Linha]);

  if not Assigned(Item) then Exit;

  if MessageDlg('Deseja remover este item?', mtConfirmation, [mbYes, mbNo], 0) <> mrYes then
    Exit;

  FPedido.Itens.Remove(Item);

  for i := Linha to StringGridProd.RowCount - 2 do
  begin
    StringGridProd.Rows[i] := StringGridProd.Rows[i + 1];
    StringGridProd.Objects[0, i] := StringGridProd.Objects[0, i + 1];
  end;

  StringGridProd.RowCount := StringGridProd.RowCount - 1;

  AtualizarTotal;
end;

procedure TFrmPedido.btnAdicionarClick(Sender: TObject);
begin
  try
    if FEditando then
      AtualizarItem
    else
      AdicionarItem;
  except
    on E: Exception do
      ShowMessage(E.Message);
  end;
end;

procedure TFrmPedido.sbtnBuscarClienteClick(Sender: TObject);
begin
  if Trim(edtIdCliente.Text) <> '' then
    BuscarClientePorId
  else
    BuscarClientePorNome;
end;

procedure TFrmPedido.sbtnBuscarProdutoClick(Sender: TObject);
begin
  BuscarProdutoPorId;
end;

procedure TFrmPedido.sbtnEditarPedidoClick(Sender: TObject);
var
  IdPedido: Integer;
  PedidoDAO: TPedidoDAO;
  ClienteDAO: TClienteDAO;
begin
  IdPedido := StrToIntDef(
    InputBox('Carregar Pedido', 'Número do pedido:', ''), 0);

  if IdPedido <= 0 then
    Exit;

  PedidoDAO := TPedidoDAO.Create;
  ClienteDAO := TClienteDAO.Create;
  try
    FreeAndNil(FPedido);
    FPedido := PedidoDAO.BuscarPorId(IdPedido);

    if not Assigned(FPedido) then
    begin
      ShowMessage('Pedido não encontrado.');
      Exit;
    end;

    FCliente := ClienteDAO.BuscarPorId(FPedido.IdCliente);

    edtIdCliente.Text   := IntToStr(FCliente.Id);
    edtNomeCliente.Text := FCliente.Nome;

    LimparGrid;

    CarregarItensNoGrid(FPedido);

  finally
    PedidoDAO.Free;
    ClienteDAO.Free;
  end;

  AtualizarBotoes;
end;

procedure TFrmPedido.sbtnExcluirPedidoClick(Sender: TObject);
var
  IdPedido: Integer;
  DAO: TPedidoDAO;
begin
  IdPedido := StrToIntDef(
    InputBox('Excluir Pedido', 'Número do pedido:', ''), 0);

  if IdPedido <= 0 then
    Exit;

  if MessageDlg('Deseja realmente excluir o pedido?',
    mtConfirmation, [mbYes, mbNo], 0) = mrNo then
    Exit;

  DAO := TPedidoDAO.Create;
  try
    DAO.Excluir(IdPedido);
  finally
    DAO.Free;
  end;

  ShowMessage('Pedido excluído com sucesso.');

  LimparTela;
  AtualizarBotoes;
end;

procedure TFrmPedido.sbtnFecharClick(Sender: TObject);
begin
  Application.Terminate;
end;

procedure TFrmPedido.SetCliente(ACliente: TCliente);
begin
  if not Assigned(ACliente) then Exit;

  FreeAndNil(FCliente);
  FCliente := ACliente;

  edtIdCliente.Text := FCliente.Id.ToString;
  edtNomeCliente.Text := FCliente.Nome;

  lstClientes.Visible := False;
end;

procedure TFrmPedido.SetProduto(AProduto: TProduto);
begin
  if not Assigned(AProduto) then
    Exit;

  FreeAndNil(FProduto);

  FProduto := AProduto;

  edtCodigoProduto.Text    := FProduto.Id.ToString;
  edtDescricaoProduto.Text := FProduto.Descricao;
  crncyValorUnit.Value     := FProduto.Preco;
  edtQuantidade.Text       := '1';
end;

procedure TFrmPedido.sbtnSalvarPedidoClick(Sender: TObject);
var
  DAO: TPedidoDAO;
begin
  dmConexao.IniciarTransacao;
  try
    DAO := TPedidoDAO.Create;
    try
      if FPedido.Id > 0 then
      begin
        DAO.Atualizar(FPedido);
        ShowMessage('Pedido atualizado com sucesso!');
      end
      else
      begin
        InformarClientePedido;
        DAO.Inserir(FPedido);
        ShowMessage('Pedido inserido com sucesso!');
      end;

      dmConexao.Commit;

      LimparTela;
    except
      dmConexao.Rollback;
      raise;
    end;
  finally
    FreeAndNil(DAO);
  end;
end;

procedure TFrmPedido.SpeedButton2Click(Sender: TObject);
begin
  LimparTela;
end;

procedure TFrmPedido.StringGridProdDblClick(Sender: TObject);
var
  Item: TItemPedido;
  Linha: Integer;
begin
  Linha := StringGridProd.Row;

  if Linha <= 0 then Exit;

  Item := TItemPedido(StringGridProd.Objects[0, Linha]);

  if not Assigned(Item) then Exit;

  FItemEditando := Item;
  FEditando := True;
  btnAdicionar.Caption := 'Atualizar';

  edtCodigoProduto.Text    := Item.Produto.Id.ToString;
  edtDescricaoProduto.Text := Item.Produto.Descricao;
  edtQuantidade.Text       := FloatToStr(Item.Quantidade);
  crncyValorUnit.Value     := Item.Produto.Preco;
end;

procedure TFrmPedido.StringGridProdKeyDown(Sender: TObject; var Key: Word;
  Shift: TShiftState);
begin
  if Key = VK_DELETE then
    RemoverItemSelecionado;
end;

end.
