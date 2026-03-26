unit uItemPedido;

interface

uses
  uProduto;

type
  TItemPedido = class
  private
    FProduto: TProduto;
    FQuantidade: Double;

    function GetValorUnitario: Currency;
    function GetDescricao: string;
    function GetIdProduto: Integer;
    function GetValorTotal: Currency;
  public
    constructor Create;
    destructor Destroy; override;

    property Produto: TProduto read FProduto write FProduto;
    property Quantidade: Double read FQuantidade write FQuantidade;

    property IdProduto: Integer read GetIdProduto;
    property Descricao: string read GetDescricao;
    property ValorUnitario: Currency read GetValorUnitario;

    property ValorTotal: Currency read GetValorTotal;
  end;

implementation

{ TItemPedido }

constructor TItemPedido.Create;
begin
  FProduto := TProduto.Create;
end;

destructor TItemPedido.Destroy;
begin
  FProduto.Free;
  inherited;
end;

function TItemPedido.GetDescricao: string;
begin
  Result := FProduto.Descricao;
end;

function TItemPedido.GetIdProduto: Integer;
begin
  Result := FProduto.Id;
end;

function TItemPedido.GetValorUnitario: Currency;
begin
  Result := FProduto.Preco;
end;

function TItemPedido.GetValorTotal: Currency;
begin
  Result := FQuantidade * FProduto.Preco;
end;

end.
