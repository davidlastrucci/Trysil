object MainForm: TMainForm
  Left = 0
  Top = 0
  Caption = 'MainForm'
  ClientHeight = 299
  ClientWidth = 635
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -11
  Font.Name = 'Tahoma'
  Font.Style = []
  OldCreateOrder = False
  Position = poDefault
  PixelsPerInch = 96
  TextHeight = 13
  object Toolbar: TPanel
    AlignWithMargins = True
    Left = 8
    Top = 8
    Width = 619
    Height = 25
    Margins.Left = 8
    Margins.Top = 8
    Margins.Right = 8
    Margins.Bottom = 4
    Align = alTop
    BevelOuter = bvNone
    TabOrder = 0
    object Bevel: TBevel
      AlignWithMargins = True
      Left = 79
      Top = 0
      Width = 2
      Height = 25
      Margins.Left = 0
      Margins.Top = 0
      Margins.Right = 4
      Margins.Bottom = 0
      Align = alLeft
      Shape = bsLeftLine
      ExplicitLeft = 316
    end
    object OpenButton: TButton
      AlignWithMargins = True
      Left = 0
      Top = 0
      Width = 75
      Height = 25
      Margins.Left = 0
      Margins.Top = 0
      Margins.Right = 4
      Margins.Bottom = 0
      Align = alLeft
      Caption = 'Open'
      TabOrder = 0
      OnClick = OpenButtonClick
    end
    object InsertButton: TButton
      AlignWithMargins = True
      Left = 85
      Top = 0
      Width = 75
      Height = 25
      Margins.Left = 0
      Margins.Top = 0
      Margins.Right = 4
      Margins.Bottom = 0
      Align = alLeft
      Caption = 'Insert'
      TabOrder = 1
      OnClick = InsertButtonClick
    end
    object EditButton: TButton
      AlignWithMargins = True
      Left = 164
      Top = 0
      Width = 75
      Height = 25
      Margins.Left = 0
      Margins.Top = 0
      Margins.Right = 4
      Margins.Bottom = 0
      Align = alLeft
      Caption = 'Edit'
      Enabled = False
      TabOrder = 2
      OnClick = EditButtonClick
    end
    object DeleteButton: TButton
      AlignWithMargins = True
      Left = 243
      Top = 0
      Width = 75
      Height = 25
      Margins.Left = 0
      Margins.Top = 0
      Margins.Right = 4
      Margins.Bottom = 0
      Align = alLeft
      Caption = 'Delete'
      Enabled = False
      TabOrder = 3
      OnClick = DeleteButtonClick
    end
  end
  object SearchTextbox: TSearchBox
    AlignWithMargins = True
    Left = 8
    Top = 37
    Width = 619
    Height = 21
    Margins.Left = 8
    Margins.Top = 0
    Margins.Right = 8
    Margins.Bottom = 4
    Align = alTop
    TabOrder = 1
    OnInvokeSearch = SearchTextboxInvokeSearch
  end
  object MasterDataListView: TListView
    AlignWithMargins = True
    Left = 8
    Top = 62
    Width = 619
    Height = 206
    Margins.Left = 8
    Margins.Top = 0
    Margins.Right = 8
    Margins.Bottom = 8
    Align = alClient
    Columns = <
      item
        Caption = 'ID'
        Width = 50
      end
      item
        Caption = 'First name'
        Width = 150
      end
      item
        Caption = 'Last name'
        Width = 150
      end
      item
        Caption = 'Company'
        Width = 200
      end
      item
        Caption = 'E-Mail'
        Width = 200
      end
      item
        Alignment = taRightJustify
        Caption = 'Phone'
        Width = 120
      end>
    HideSelection = False
    ReadOnly = True
    RowSelect = True
    SmallImages = ImageList
    TabOrder = 2
    ViewStyle = vsReport
    OnDblClick = MasterDataListViewDblClick
    OnSelectItem = MasterDataListViewSelectItem
  end
  object StatusBar: TPanel
    Left = 0
    Top = 276
    Width = 635
    Height = 23
    Align = alBottom
    BevelOuter = bvNone
    TabOrder = 3
    object SelectedPanel: TPanel
      AlignWithMargins = True
      Left = 8
      Top = 0
      Width = 337
      Height = 23
      Margins.Left = 8
      Margins.Top = 0
      Margins.Right = 0
      Margins.Bottom = 0
      Align = alLeft
      Alignment = taLeftJustify
      BevelOuter = bvNone
      TabOrder = 0
    end
    object CounterPanel: TPanel
      AlignWithMargins = True
      Left = 442
      Top = 0
      Width = 185
      Height = 23
      Margins.Left = 0
      Margins.Top = 0
      Margins.Right = 8
      Margins.Bottom = 0
      Align = alRight
      Alignment = taRightJustify
      BevelOuter = bvNone
      TabOrder = 1
    end
  end
  object ImageList: TImageList
    Height = 24
    Width = 1
    Left = 8
    Top = 96
  end
  object ApplicationEvents: TApplicationEvents
    OnIdle = ApplicationEventsIdle
    Left = 8
    Top = 68
  end
end
