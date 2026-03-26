unit uPedidoDAO;

interface

uses
  System.SysUtils,
  System.Generics.Collections,
  FireDAC.Comp.Client,
  Data.DB,
  uPedido,
  uItemPedido,
  uProduto,
  udmConexao;

type
  TPedidoDAO = class
  private
    procedure ValidarPedido(APedido: TPedido);
  public
    constructor Create;
    procedure Inserir(APedido: TPedido);
    procedure Excluir(AId: Integer);
    procedure Atualizar(APedido: TPedido);
    function BuscarPorId(AId: Integer): TPedido;
  end;

implementation

{ TPedidoDAO }

procedure TPedidoDAO.Atualizar(APedido: TPedido);
var
  Qry: TFDQuery;
  Item: TItemPedido;
  NovaTransacao: Boolean;
begin
  ValidarPedido(APedido);

  if APedido.Id <= 0 then
    raise Exception.Create('Pedido inválido para atualização.');

  Qry := TFDQuery.Create(nil);
  try
    Qry.Connection := dmConexao.FDConnection;

    NovaTransacao := not dmConexao.FDConnection.InTransaction;

    if NovaTransacao then
      dmConexao.IniciarTransacao;

    try
      Qry.SQL.Text :=
        'UPDATE pedidos SET ' +
        'cliente_id = :cliente_id, ' +
        'valor_total = :valor_total, ' +
        'data_emissao = :data_emissao ' +
        'WHERE numero = :id';

      Qry.ParamByName('cliente_id').AsInteger := APedido.IdCliente;
      Qry.ParamByName('valor_total').AsCurrency := APedido.ValorTotal;
      Qry.ParamByName('data_emissao').AsDateTime := APedido.DataEmissao;
      Qry.ParamByName('id').AsInteger := APedido.Id;

      Qry.ExecSQL;

      Qry.SQL.Text := 'DELETE FROM pedido_itens WHERE numero_pedido = :id';
      Qry.ParamByName('id').AsInteger := APedido.Id;
      Qry.ExecSQL;

      Qry.SQL.Text :=
        'INSERT INTO pedido_itens ' +
        '(numero_pedido, produto_id, quantidade, valor_unitario, valor_total) ' +
        'VALUES (:numero_pedido, :produto_id, :quantidade, :valor_unitario, :valor_total)';

      Qry.Prepare;

      for Item in APedido.Itens do
      begin
        Qry.ParamByName('numero_pedido').AsInteger := APedido.Id;
        Qry.ParamByName('produto_id').AsInteger := Item.Produto.Id;
        Qry.ParamByName('quantidade').AsFloat := Item.Quantidade;
        Qry.ParamByName('valor_unitario').AsCurrency := Item.Produto.Preco;
        Qry.ParamByName('valor_total').AsCurrency := Item.ValorTotal;

        Qry.ExecSQL;
      end;

      if NovaTransacao then
        dmConexao.Commit;

    except
      on E: Exception do
      begin
        if NovaTransacao then
          dmConexao.Rollback;

        raise Exception.CreateFmt(
          'Erro ao atualizar pedido %d: %s',
          [APedido.Id, E.Message]
        );
      end;
    end;

  finally
    Qry.Free;
  end;
end;

function TPedidoDAO.BuscarPorId(AId: Integer): TPedido;
var
  QryPedido, QryItens: TFDQuery;
  Pedido: TPedido;
  Item: TItemPedido;
begin
  try
    if AId <= 0 then
      raise Exception.Create('Pedido inválido.');

    Pedido := TPedido.Create;

    QryPedido := TFDQuery.Create(nil);
    QryItens  := TFDQuery.Create(nil);

    try
      QryPedido.Connection := dmConexao.FDConnection;
      QryItens.Connection  := dmConexao.FDConnection;

      QryPedido.SQL.Text :=
        'SELECT numero, cliente_id, data_emissao, valor_total ' +
        'FROM pedidos WHERE numero = :id';

      QryPedido.ParamByName('id').AsInteger := AId;
      QryPedido.Open;

      if QryPedido.IsEmpty then
        raise Exception.Create('Pedido não encontrado.');

      Pedido.Id := QryPedido.FieldByName('numero').AsInteger;
      Pedido.IdCliente := QryPedido.FieldByName('cliente_id').AsInteger;
      Pedido.DataEmissao := QryPedido.FieldByName('data_emissao').AsDateTime;

      QryItens.SQL.Text :=
                          'SELECT ' +
                          'pi.produto_id, p.descricao, ' +
                          'pi.quantidade, pi.valor_unitario, pi.valor_total ' +
                          'FROM pedido_itens pi ' +
                          'JOIN produtos p ON p.codigo = pi.produto_id ' +
                          'WHERE pi.numero_pedido = :id';

      QryItens.ParamByName('id').AsInteger := AId;
      QryItens.Open;

      while not QryItens.Eof do
      begin
        Item := TItemPedido.Create;

        Item.Quantidade := QryItens.FieldByName('quantidade').AsFloat;

        Item.Produto := TProduto.Create;
        Item.Produto.Id := QryItens.FieldByName('produto_id').AsInteger;
        Item.Produto.Descricao := QryItens.FieldByName('descricao').AsString;
        Item.Produto.Preco := QryItens.FieldByName('valor_unitario').AsCurrency;

        Pedido.AdicionarItem(Item);

        QryItens.Next;
      end;

      Result := Pedido;

    except
      Pedido.Free;
      raise;
    end;

  finally
    QryPedido.Free;
    QryItens.Free;
  end;
end;

constructor TPedidoDAO.Create;
begin

end;

procedure TPedidoDAO.Excluir(AId: Integer);
var
  Qry: TFDQuery;
  NovaTransacao: Boolean;
begin
  if AId <= 0 then
    raise Exception.Create('Pedido inválido para exclusão.');

  Qry := TFDQuery.Create(nil);
  try
    Qry.Connection := dmConexao.FDConnection;

    NovaTransacao := not dmConexao.FDConnection.InTransaction;

    if NovaTransacao then
      dmConexao.IniciarTransacao;

    try
      Qry.SQL.Text := 'DELETE FROM pedido_itens WHERE numero_pedido = :id';
      Qry.ParamByName('id').AsInteger := AId;
      Qry.ExecSQL;

      Qry.SQL.Text := 'DELETE FROM pedidos WHERE numero = :id';
      Qry.ParamByName('id').AsInteger := AId;
      Qry.ExecSQL;

      if NovaTransacao then
        dmConexao.Commit;

      if Qry.RowsAffected = 0 then
        raise Exception.Create('Pedido não encontrado para exclusão.');

    except
      if NovaTransacao then
        dmConexao.Rollback;

      raise;
    end;

  finally
    Qry.Free;
  end;
end;

procedure TPedidoDAO.Inserir(APedido: TPedido);
var
  QryPedido, QryItem: TFDQuery;
  Item: TItemPedido;
  IdPedido: Integer;
  NovaTransacao: Boolean;
begin
  ValidarPedido(APedido);

  QryPedido := TFDQuery.Create(nil);
  QryItem   := TFDQuery.Create(nil);

  try
    QryPedido.Connection := dmConexao.FDConnection;
    QryItem.Connection   := dmConexao.FDConnection;

    NovaTransacao := not dmConexao.FDConnection.InTransaction;

    if NovaTransacao then
      dmConexao.IniciarTransacao;

    try
      QryPedido.SQL.Text :=
        'INSERT INTO pedidos (cliente_id, valor_total, data_emissao) ' +
        'VALUES (:cliente_id, :valor_total, :data_emissao)';

      QryPedido.ParamByName('cliente_id').AsInteger   := APedido.IdCliente;
      QryPedido.ParamByName('valor_total').AsCurrency := APedido.ValorTotal;
      QryPedido.ParamByName('data_emissao').AsDateTime := APedido.DataEmissao;

      QryPedido.ExecSQL;

      QryPedido.SQL.Text := 'SELECT LAST_INSERT_ID() AS ID';
      QryPedido.Open;

      IdPedido := QryPedido.FieldByName('ID').AsInteger;
      APedido.Id := IdPedido;

      QryItem.SQL.Text :=
        'INSERT INTO pedido_itens ' +
        '(numero_pedido, produto_id, quantidade, valor_unitario, valor_total) ' +
        'VALUES (:numero_pedido, :produto_id, :quantidade, :valor_unitario, :valor_total)';

      QryItem.Prepare;

      for Item in APedido.Itens do
      begin
        QryItem.ParamByName('numero_pedido').AsInteger := IdPedido;
        QryItem.ParamByName('produto_id').AsInteger := Item.Produto.Id;
        QryItem.ParamByName('quantidade').AsFloat := Item.Quantidade;
        QryItem.ParamByName('valor_unitario').AsCurrency := Item.Produto.Preco;
        QryItem.ParamByName('valor_total').AsCurrency := Item.ValorTotal;

        QryItem.ExecSQL;
      end;

      if NovaTransacao then
        dmConexao.Commit;

    except
      on E: Exception do
      begin
        if NovaTransacao then
          dmConexao.Rollback;

        raise Exception.CreateFmt(
          'Erro ao salvar pedido (Cliente: %d): %s',
          [APedido.IdCliente, E.Message]
        );
      end;
    end;

  finally
    QryPedido.Free;
    QryItem.Free;
  end;
end;

procedure TPedidoDAO.ValidarPedido(APedido: TPedido);
begin
  if not Assigned(APedido) then
    raise Exception.Create('Pedido não informado.');

  if APedido.IdCliente <= 0 then
    raise Exception.Create('Cliente não informado.');

  if not APedido.PossuiItens then
    raise Exception.Create('Pedido deve possuir ao menos um item.');
end;

end.
