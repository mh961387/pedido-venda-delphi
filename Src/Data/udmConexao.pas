unit udmConexao;

interface

uses
  System.SysUtils, System.Classes, FireDAC.Stan.Intf, FireDAC.Stan.Option,
  FireDAC.Stan.Error, FireDAC.UI.Intf, FireDAC.Phys.Intf, FireDAC.Stan.Def,
  FireDAC.Stan.Pool, FireDAC.Stan.Async, FireDAC.Phys, FireDAC.VCLUI.Wait,
  FireDAC.Phys.MySQLDef, FireDAC.Stan.Param, FireDAC.DatS, FireDAC.DApt.Intf,
  FireDAC.DApt, Data.DB, FireDAC.Comp.DataSet, FireDAC.Comp.Client,
  FireDAC.Phys.MySQL, System.IniFiles, Winapi.ShellAPI, Winapi.Windows, Vcl.Dialogs,
  Vcl.Forms;

type
  TdmConexao = class(TDataModule)
    FDConnection: TFDConnection;
    FDPhysMySQLDriverLink: TFDPhysMySQLDriverLink;
    FDQuery: TFDQuery;
    procedure DataModuleCreate(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
    function TestarConexao: Boolean;
    procedure IniciarTransacao;
    procedure Commit;
    procedure Rollback;
    procedure CarregarConfiguracoes;
    procedure CriarINIpadrao(const Caminho: string);
    function TratarErroFD(E: EFDDBEngineException): string;
    procedure TratarFalhaConexao(const MsgErro: string);
    procedure ValidarDriver;
  end;

var
  dmConexao: TdmConexao;

implementation

{%CLASSGROUP 'Vcl.Controls.TControl'}

{$R *.dfm}

procedure TdmConexao.CarregarConfiguracoes;
var
  Ini: TIniFile;
  CaminhoINI: string;
begin
  CaminhoINI := ExtractFilePath(ParamStr(0)) + 'config.ini';

  if not FileExists(CaminhoINI) then
    CriarINIpadrao(CaminhoINI);

  Ini := TIniFile.Create(CaminhoINI);
  try
    FDPhysMySQLDriverLink.VendorLib :=
      Ini.ReadString('Driver', 'VendorLib', 'libmysql.dll');

    ValidarDriver;

    FDConnection.Params.Clear;

    FDConnection.Params.Add('DriverID=' + Ini.ReadString('Banco', 'DriverID', 'MySQL'));
    FDConnection.Params.Add('Server=' + Ini.ReadString('Banco', 'Server', 'localhost'));
    FDConnection.Params.Add('Port=' + Ini.ReadString('Banco', 'Port', '3306'));
    FDConnection.Params.Add('Database=' + Ini.ReadString('Banco', 'Database', 'faturamento'));
    FDConnection.Params.Add('User_Name=' + Ini.ReadString('Banco', 'User_Name', 'root'));
    FDConnection.Params.Add('Password=' + Ini.ReadString('Banco', 'Password', ''));

    FDConnection.LoginPrompt := False;

  finally
    Ini.Free;
  end;
end;

procedure TdmConexao.CriarINIpadrao(const Caminho: string);
var
  Ini: TIniFile;
begin
  Ini := TIniFile.Create(Caminho);
  try
    Ini.WriteString('Banco', 'DriverID', 'MySQL');
    Ini.WriteString('Banco', 'Server', 'localhost');
    Ini.WriteString('Banco', 'Port', '3306');
    Ini.WriteString('Banco', 'Database', 'faturamento');
    Ini.WriteString('Banco', 'User_Name', 'root');
    Ini.WriteString('Banco', 'Password', '');

    Ini.WriteString('Driver', 'VendorLib', ExtractFilePath(ParamStr(0))+ 'libmysql.dll');
  finally
    Ini.Free;
  end;
end;

procedure TdmConexao.Commit;
begin
  if FDConnection.InTransaction then
    FDConnection.Commit;
end;

procedure TdmConexao.DataModuleCreate(Sender: TObject);
begin
  try
    CarregarConfiguracoes;
    FDConnection.Connected := True;
  except
    on E: EFDDBEngineException do
      TratarFalhaConexao(TratarErroFD(E));

    on E: Exception do
      TratarFalhaConexao('Erro inesperado ao conectar: ' + E.Message);
  end;
end;

procedure TdmConexao.IniciarTransacao;
begin
  if not FDConnection.InTransaction then
    FDConnection.StartTransaction;
end;

procedure TdmConexao.Rollback;
begin
  if FDConnection.InTransaction then
    FDConnection.Rollback;
end;

function TdmConexao.TestarConexao: Boolean;
begin
  Result := FDConnection.Connected;
end;

function TdmConexao.TratarErroFD(E: EFDDBEngineException): string;
var
  Msg: string;
begin
  Msg := LowerCase(E.Message);

  if Pos('libmysql', Msg) > 0 then
    Exit('Não foi possível localizar a biblioteca do MySQL (libmysql.dll). Verifique se o arquivo está na pasta da aplicação.');

  if Pos('access denied', Msg) > 0 then
    Exit('Usuário ou senha inválidos. Verifique as credenciais no arquivo config.ini.');

  if Pos('unknown database', Msg) > 0 then
    Exit('Banco de dados não encontrado. Verifique o nome do banco no config.ini.');

  if Pos('can''t connect', Msg) > 0 then
    Exit('Não foi possível conectar ao servidor MySQL. Verifique o endereço e se o servidor está ativo.');

  if Pos('timeout', Msg) > 0 then
    Exit('Tempo de conexão excedido. Verifique a rede ou o servidor.');

  if Pos('connection refused', Msg) > 0 then
    Exit('Conexão recusada. Verifique a porta e o servidor MySQL.');

  Result := 'Erro ao conectar com o banco: ' + E.Message;
end;

procedure TdmConexao.TratarFalhaConexao(const MsgErro: string);
var
  CaminhoINI: string;
begin
  CaminhoINI := ExtractFilePath(ParamStr(0)) + 'config.ini';

  MessageDlg(MsgErro + sLineBreak + sLineBreak +
             'O arquivo de configuração será aberto para verificação.',
             mtError, [mbOK], 0);

  ShellExecute(0, 'open', PChar(CaminhoINI), nil, nil, SW_SHOWNORMAL);

  Application.Terminate;

   Abort;
end;

procedure TdmConexao.ValidarDriver;
begin
  if not FileExists(FDPhysMySQLDriverLink.VendorLib) then
    TratarFalhaConexao(
      'Biblioteca do MySQL não encontrada: ' + FDPhysMySQLDriverLink.VendorLib
    );
end;

end.
