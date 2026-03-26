program ProjetoFaturamento;

uses
  Vcl.Forms,
  frmPedidoVenda in 'View\frmPedidoVenda.pas' {FrmPedido},
  udmConexao in 'Data\udmConexao.pas' {dmConexao: TDataModule},
  uCliente in 'Model\uCliente.pas',
  uClienteDAO in 'Dao\uClienteDAO.pas',
  uProduto in 'Model\uProduto.pas',
  uProdutoDAO in 'Dao\uProdutoDAO.pas',
  uItemPedido in 'Model\uItemPedido.pas',
  uPedido in 'Model\uPedido.pas',
  uPedidoDAO in 'Dao\uPedidoDAO.pas';

{$R *.res}

begin
  Application.Initialize;
  Application.MainFormOnTaskbar := True;
  Application.CreateForm(TdmConexao, dmConexao);
  Application.CreateForm(TFrmPedido, FrmPedido);
  Application.Run;
end.
