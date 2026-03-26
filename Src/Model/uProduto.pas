unit uProduto;

interface

type
  TProduto = class
  private
    FId: Integer;
    FDescricao: string;
    FPreco: Currency;
  public
    property Id: Integer read FId write FId;
    property Descricao: string read FDescricao write FDescricao;
    property Preco: Currency read FPreco write FPreco;
    function Clone: TProduto;
  end;

implementation

{ TProduto }

function TProduto.Clone: TProduto;
begin
  Result := TProduto.Create;
  Result.Id := Self.Id;
  Result.Descricao := Self.Descricao;
  Result.Preco := Self.Preco;
end;

end.
