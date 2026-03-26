unit uCliente;

interface

type
  TCliente = class
  private
    FId: Integer;
    FNome: string;
    FCidade: string;
    FUF: string;
  public
    property Id: Integer read FId write FId;
    property Nome: string read FNome write FNome;
    property Cidade: string read FCidade write FCidade;
    property UF: string read FUF write FUF;
  end;

implementation

end.
