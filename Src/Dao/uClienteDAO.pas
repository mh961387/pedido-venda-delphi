unit uClienteDAO;

interface

uses
  System.SysUtils, System.Generics.Collections,
  FireDAC.Comp.Client,
  uCliente, udmConexao;

type
  TClienteDAO = class
  private
  public
    constructor Create;

    function BuscarPorId(AId: Integer): TCliente;
    function BuscarPorNome(ANome: string): TFDQuery;
  end;

implementation

{ TClienteDAO }

constructor TClienteDAO.Create;
begin

end;

function TClienteDAO.BuscarPorId(AId: Integer): TCliente;
var
  Qry: TFDQuery;
begin
  Result := nil;
  Qry := TFDQuery.Create(nil);
  try
    Qry.Connection := dmConexao.FDConnection;
    Qry.SQL.Text := 'SELECT * FROM clientes WHERE codigo = :id';
    Qry.ParamByName('id').AsInteger := AId;
    Qry.Open;

    if not Qry.IsEmpty then
    begin
      Result := TCliente.Create;
      Result.Id := Qry.FieldByName('codigo').AsInteger;
      Result.Nome := Qry.FieldByName('nome').AsString;
      Result.Cidade := Qry.FieldByName('cidade').AsString;
      Result.UF := Qry.FieldByName('uf').AsString;
    end;

  finally
    Qry.Free;
  end;
end;

function TClienteDAO.BuscarPorNome(ANome: string): TFDQuery;
begin
  Result := TFDQuery.Create(nil);

  Result.Connection := dmConexao.FDConnection;
  Result.SQL.Text :=
    'SELECT codigo, nome FROM clientes ' +
    'WHERE nome LIKE :nome ' +
    'ORDER BY nome LIMIT 10';

  Result.ParamByName('nome').AsString := ANome + '%';
  Result.Open;
end;

end.
