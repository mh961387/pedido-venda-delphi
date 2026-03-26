unit uProdutoDAO;

interface

uses
  System.SysUtils,
  FireDAC.Comp.Client,
  uProduto, udmConexao;

type
  TProdutoDAO = class
  private

  public
    constructor Create;

    function BuscarPorId(AId: Integer): TProduto;
    function BuscarPorDescricao(ADescricao: string): TProduto;
  end;

implementation

{ TProdutoDAO }

constructor TProdutoDAO.Create;
begin

end;

function TProdutoDAO.BuscarPorId(AId: Integer): TProduto;
var
  Qry: TFDQuery;
begin
  Result := nil;
  Qry := TFDQuery.Create(nil);
  try
    Qry.Connection := dmConexao.FDConnection;
    Qry.SQL.Text := 'SELECT * FROM produtos WHERE codigo = :id';
    Qry.ParamByName('id').AsInteger := AId;
    Qry.Open;

    if not Qry.IsEmpty then
    begin
      Result := TProduto.Create;
      Result.Id := Qry.FieldByName('codigo').AsInteger;
      Result.Descricao := Qry.FieldByName('descricao').AsString;
      Result.Preco := Qry.FieldByName('preco_venda').AsCurrency;
    end;

    if Result = nil then
      raise Exception.Create('Produto não encontrado.');

  finally
    Qry.Free;
  end;
end;

function TProdutoDAO.BuscarPorDescricao(ADescricao: string): TProduto;
var
  Qry: TFDQuery;
begin
  Result := nil;
  Qry := TFDQuery.Create(nil);
  try
    Qry.Connection := dmConexao.FDConnection;
    Qry.SQL.Text :=
      'SELECT * FROM produtos WHERE descricao LIKE :desc LIMIT 1';

    Qry.ParamByName('desc').AsString := '%' + ADescricao + '%';
    Qry.Open;

    if not Qry.IsEmpty then
    begin
      Result := TProduto.Create;
      Result.Id := Qry.FieldByName('codigo').AsInteger;
      Result.Descricao := Qry.FieldByName('descricao').AsString;
      Result.Preco := Qry.FieldByName('preco_venda').AsCurrency;
    end;

    if Result = nil then
      raise Exception.Create('Produto não encontrado.');

  finally
    Qry.Free;
  end;
end;

end.
