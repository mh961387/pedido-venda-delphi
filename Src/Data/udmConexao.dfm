object dmConexao: TdmConexao
  OldCreateOrder = False
  OnCreate = DataModuleCreate
  Height = 150
  Width = 215
  object FDConnection: TFDConnection
    Left = 16
    Top = 16
  end
  object FDPhysMySQLDriverLink: TFDPhysMySQLDriverLink
    Left = 88
    Top = 56
  end
  object FDQuery: TFDQuery
    Connection = FDConnection
    Left = 152
    Top = 16
  end
end
