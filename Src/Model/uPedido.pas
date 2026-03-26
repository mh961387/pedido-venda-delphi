unit uPedido;

interface

uses
  System.SysUtils,
  System.Generics.Collections,
  uItemPedido;

type
  TPedido = class
  private
    FId: Integer;
    FIdCliente: Integer;
    FDataEmissao: TDateTime;
    FItens: TObjectList<TItemPedido>;

    function GetValorTotal: Currency;
  public
    constructor Create;
    destructor Destroy; override;

    procedure AdicionarItem(AItem: TItemPedido);
    procedure RemoverItem(AItem: TItemPedido);
    procedure LimparItens;

    function PossuiItens: Boolean;

    property Id: Integer read FId write FId;
    property IdCliente: Integer read FIdCliente write FIdCliente;
    property DataEmissao: TDateTime read FDataEmissao write FDataEmissao;

    property Itens: TObjectList<TItemPedido> read FItens;
    property ValorTotal: Currency read GetValorTotal;
    function BuscarItemPorProduto(AProdutoId: Integer): TItemPedido;
    procedure ValidarItem(AItem: TItemPedido);
  end;

implementation

{ TPedido }

function TPedido.BuscarItemPorProduto(AProdutoId: Integer): TItemPedido;
var
  Item: TItemPedido;
begin
  Result := nil;

  for Item in FItens do
  begin
    if Item.Produto.Id = AProdutoId then
      Exit(Item);
  end;
end;

constructor TPedido.Create;
begin
  FItens := TObjectList<TItemPedido>.Create(True);
  FDataEmissao := Now;
end;

destructor TPedido.Destroy;
begin
  FItens.Free;
  inherited;
end;

procedure TPedido.AdicionarItem(AItem: TItemPedido);
var
  ItemExistente: TItemPedido;
begin
  ValidarItem(AItem);
  FItens.Add(AItem);
end;

procedure TPedido.RemoverItem(AItem: TItemPedido);
begin
  FItens.Remove(AItem);
end;

procedure TPedido.ValidarItem(AItem: TItemPedido);
begin
  if not Assigned(AItem) then
    raise Exception.Create('Item inválido.');

  if not Assigned(AItem.Produto) then
    raise Exception.Create('Produto não informado.');

  if AItem.Quantidade <= 0 then
    raise Exception.Create('Quantidade deve ser maior que zero.');
end;

procedure TPedido.LimparItens;
begin
  FItens.Clear;
end;

function TPedido.PossuiItens: Boolean;
begin
  Result := FItens.Count > 0;
end;

function TPedido.GetValorTotal: Currency;
var
  Item: TItemPedido;
begin
  Result := 0;

  for Item in FItens do
    Result := Result + Item.ValorTotal;
end;

end.
