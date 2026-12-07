inherited TDesignForm: TTDesignForm
  ClientHeight = 594
  ClientWidth = 1046
  Color = clWhite
  OnDblClick = EditEntity
  OnShow = FormShow
  TextHeight = 15
  inherited ContentPanel: TPanel
    Width = 1046
    Height = 545
    object ListViewPanel: TPanel
      AlignWithMargins = True
      Left = 322
      Top = 8
      Width = 716
      Height = 529
      Margins.Left = 2
      Margins.Top = 8
      Margins.Right = 8
      Margins.Bottom = 8
      Align = alClient
      BevelOuter = bvNone
      Caption = 'ListViewPanel'
      ShowCaption = False
      TabOrder = 1
      object ListView: TListView
        Left = 0
        Top = 54
        Width = 716
        Height = 475
        Align = alClient
        Columns = <
          item
            Caption = 'Property name'
            Width = 200
          end
          item
            Caption = 'Column name'
            Width = 200
          end
          item
            Caption = 'Type'
            Width = 200
          end
          item
            Alignment = taRightJustify
            Caption = 'Size'
            Width = 80
          end>
        ReadOnly = True
        RowSelect = True
        TabOrder = 0
        ViewStyle = vsReport
        OnCreateItemClass = ListViewCreateItemClass
        OnDblClick = EditProperty
      end
      object ListViewTitlePanel: TPanel
        AlignWithMargins = True
        Left = 6
        Top = 4
        Width = 710
        Height = 20
        Margins.Left = 6
        Margins.Top = 4
        Margins.Right = 0
        Margins.Bottom = 0
        Align = alTop
        Alignment = taLeftJustify
        BevelOuter = bvNone
        Caption = 'Properties'
        TabOrder = 1
      end
      object ListViewToolBarPanel: TPanel
        Left = 0
        Top = 24
        Width = 716
        Height = 30
        Align = alTop
        Alignment = taLeftJustify
        BevelOuter = bvNone
        TabOrder = 2
        object AddNewPropertyButton: TSpeedButton
          AlignWithMargins = True
          Left = 0
          Top = 0
          Width = 28
          Height = 28
          Margins.Left = 0
          Margins.Top = 0
          Margins.Right = 0
          Margins.Bottom = 2
          Action = AddNewPropertyAction
          Align = alLeft
          Flat = True
          ParentShowHint = False
          ShowHint = True
          ExplicitLeft = 574
          ExplicitTop = -2
        end
        object DeletePropertyButton: TSpeedButton
          AlignWithMargins = True
          Left = 56
          Top = 0
          Width = 28
          Height = 28
          Margins.Left = 0
          Margins.Top = 0
          Margins.Right = 0
          Margins.Bottom = 2
          Action = DeletePropertyAction
          Align = alLeft
          Flat = True
          ParentShowHint = False
          ShowHint = True
          ExplicitLeft = 562
          ExplicitTop = -2
        end
        object EditPropertyButton: TSpeedButton
          AlignWithMargins = True
          Left = 28
          Top = 0
          Width = 28
          Height = 28
          Margins.Left = 0
          Margins.Top = 0
          Margins.Right = 0
          Margins.Bottom = 2
          Action = EditPropertyAction
          Align = alLeft
          Flat = True
          ParentShowHint = False
          ShowHint = True
          ExplicitLeft = 24
          ExplicitTop = 1
        end
        object MovePropertyUpButton: TSpeedButton
          AlignWithMargins = True
          Left = 88
          Top = 0
          Width = 28
          Height = 28
          Margins.Left = 4
          Margins.Top = 0
          Margins.Right = 0
          Margins.Bottom = 2
          Action = MovePropertyUpAction
          Align = alLeft
          Flat = True
          ParentShowHint = False
          ShowHint = True
          ExplicitLeft = 84
        end
        object MovePropertyDownButton: TSpeedButton
          AlignWithMargins = True
          Left = 116
          Top = 0
          Width = 28
          Height = 28
          Margins.Left = 0
          Margins.Top = 0
          Margins.Right = 0
          Margins.Bottom = 2
          Action = MovePropertyDownAction
          Align = alLeft
          Flat = True
          ParentShowHint = False
          ShowHint = True
          ExplicitLeft = 112
        end
        object IndexesButton: TSpeedButton
          AlignWithMargins = True
          Left = 148
          Top = 0
          Width = 28
          Height = 28
          Margins.Left = 4
          Margins.Top = 0
          Margins.Right = 0
          Margins.Bottom = 2
          Action = IndexesAction
          Align = alLeft
          Flat = True
          ParentShowHint = False
          ShowHint = True
        end
      end
    end
    object TreeViewPanel: TPanel
      AlignWithMargins = True
      Left = 68
      Top = 8
      Width = 250
      Height = 529
      Margins.Left = 68
      Margins.Top = 8
      Margins.Right = 2
      Margins.Bottom = 8
      Align = alLeft
      BevelOuter = bvNone
      Caption = 'TreeViewPanel'
      ShowCaption = False
      TabOrder = 0
      object TreeView: TTreeView
        Left = 0
        Top = 54
        Width = 250
        Height = 475
        Align = alClient
        HideSelection = False
        Indent = 27
        ReadOnly = True
        ShowButtons = False
        ShowLines = False
        ShowRoot = False
        SortType = stText
        TabOrder = 0
        OnChange = TreeViewChange
        OnCreateNodeClass = TreeViewCreateNodeClass
        OnDblClick = EditEntity
      end
      object TreeViewTitlePanel: TPanel
        AlignWithMargins = True
        Left = 6
        Top = 4
        Width = 244
        Height = 20
        Margins.Left = 6
        Margins.Top = 4
        Margins.Right = 0
        Margins.Bottom = 0
        Align = alTop
        Alignment = taLeftJustify
        BevelOuter = bvNone
        Caption = 'Entities'
        TabOrder = 1
      end
      object TreeViewToolBarPanel: TPanel
        Left = 0
        Top = 24
        Width = 250
        Height = 30
        Align = alTop
        Alignment = taLeftJustify
        BevelOuter = bvNone
        ShowCaption = False
        TabOrder = 2
        object AddNewEntityButton: TSpeedButton
          AlignWithMargins = True
          Left = 0
          Top = 0
          Width = 28
          Height = 28
          Margins.Left = 0
          Margins.Top = 0
          Margins.Right = 0
          Margins.Bottom = 2
          Action = AddNewEntityAction
          Align = alLeft
          Flat = True
          ParentShowHint = False
          ShowHint = True
          ExplicitLeft = 20
          ExplicitTop = 2
        end
        object DeleteEntityButton: TSpeedButton
          AlignWithMargins = True
          Left = 56
          Top = 0
          Width = 28
          Height = 28
          Margins.Left = 0
          Margins.Top = 0
          Margins.Right = 0
          Margins.Bottom = 2
          Action = DeleteEntityAction
          Align = alLeft
          Flat = True
          ParentShowHint = False
          ShowHint = True
          ExplicitLeft = 20
          ExplicitTop = 2
        end
        object EditEntityButton: TSpeedButton
          AlignWithMargins = True
          Left = 28
          Top = 0
          Width = 28
          Height = 28
          Margins.Left = 0
          Margins.Top = 0
          Margins.Right = 0
          Margins.Bottom = 2
          Action = EditEntityAction
          Align = alLeft
          Flat = True
          ParentShowHint = False
          ShowHint = True
          ExplicitLeft = 20
          ExplicitTop = 1
        end
      end
    end
  end
  inherited ButtonsPanel: TPanel
    Top = 545
    Width = 1046
    object SaveButton: TButton
      AlignWithMargins = True
      Left = 880
      Top = 12
      Width = 75
      Height = 25
      Margins.Left = 0
      Margins.Top = 0
      Margins.Right = 4
      Margins.Bottom = 0
      Align = alRight
      Caption = '&Save'
      Default = True
      TabOrder = 0
      OnClick = SaveButtonClick
    end
    object CancelButton: TButton
      Left = 959
      Top = 12
      Width = 75
      Height = 25
      Align = alRight
      Cancel = True
      Caption = '&Cancel'
      ModalResult = 2
      TabOrder = 1
    end
  end
  object ActionList: TActionList
    OnUpdate = ActionListUpdate
    Left = 36
    Top = 68
    object AddNewEntityAction: TAction
      Hint = 'Add new entity'
      ImageIndex = 0
      OnExecute = AddNewEntity
    end
    object EditEntityAction: TAction
      Enabled = False
      Hint = 'Edit entity'
      ImageIndex = 1
      OnExecute = EditEntity
    end
    object DeleteEntityAction: TAction
      Enabled = False
      Hint = 'Delete entity'
      ImageIndex = 2
      OnExecute = DeleteEntity
    end
    object AddNewPropertyAction: TAction
      Enabled = False
      Hint = 'Add new property'
      ImageIndex = 3
      OnExecute = AddNewProperty
    end
    object EditPropertyAction: TAction
      Enabled = False
      Hint = 'Edit property'
      ImageIndex = 4
      OnExecute = EditProperty
    end
    object DeletePropertyAction: TAction
      Enabled = False
      Hint = 'Delete property'
      ImageIndex = 5
      OnExecute = DeleteProperty
    end
    object MovePropertyUpAction: TAction
      Enabled = False
      Hint = 'Move property up'
      ImageIndex = 6
      ShortCut = 16422
      OnExecute = MovePropertyUp
    end
    object MovePropertyDownAction: TAction
      Enabled = False
      Hint = 'Move property down'
      ImageIndex = 7
      ShortCut = 16424
      OnExecute = MovePropertyDown
    end
    object IndexesAction: TAction
      Enabled = False
      Hint = 'Indexes'
      ImageIndex = 8
      OnExecute = ShowIndexes
    end
  end
end
