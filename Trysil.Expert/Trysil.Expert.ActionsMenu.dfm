object TActionsMenuDatamodule: TTActionsMenuDatamodule
  Height = 480
  Width = 640
  object ActionLists: TActionList
    Left = 136
    Top = 28
    object TTEDesignAction: TAction
      Category = 'Trysil'
      Caption = 'Design entity model'
      Hint = 'Design entity model'
      OnExecute = TTEDesignActionExecute
      OnUpdate = TTEDesignActionUpdate
    end
    object TTEGenerateSQLAction: TAction
      Category = 'Trysil'
      Caption = 'Generate DDL script'
      Hint = 'Generate DDL script'
      OnExecute = TTEGenerateSQLActionExecute
      OnUpdate = TTEGenerateSQLActionUpdate
    end
    object TTEGenerateModelAction: TAction
      Category = 'Trysil'
      Caption = 'Generate entity model'
      Hint = 'Generate entity model'
      OnExecute = TTEGenerateModelActionExecute
      OnUpdate = TTEGenerateModelActionUpdate
    end
    object TTEInstallSkillsAction: TAction
      Category = 'Trysil'
      Caption = 'Install AI assistant skills'
      Hint = 'Install AI assistant skills into the active project'
      OnExecute = TTEInstallSkillsActionExecute
      OnUpdate = TTEInstallSkillsActionUpdate
    end
    object TTENewAPIRESTAction: TAction
      Category = 'Trysil'
      Caption = 'Create new Trysil API REST'
      Hint = 'Create new Trysil API REST'
      OnExecute = TTENewAPIRESTActionExecute
      OnUpdate = TTENewAPIRESTActionUpdate
    end
    object TTESettingsAction: TAction
      Category = 'Trysil'
      Caption = 'Settings'
      Hint = 'Trysil settings'
      OnExecute = TTESettingsActionExecute
      OnUpdate = TTESettingsActionUpdate
    end
    object TTEAboutAction: TAction
      Category = 'Trysil'
      Caption = 'About Trysil'
      Hint = 'About Trysil'
      OnExecute = TTEAboutActionExecute
    end
  end
  object PopupMenu: TPopupMenu
    Left = 228
    Top = 28
    object TTEDesignMenuItem: TMenuItem
      Action = TTEDesignAction
    end
    object TTESeparator01MenuItem: TMenuItem
      Caption = '-'
    end
    object TTEGenerateSQLMenuItem: TMenuItem
      Action = TTEGenerateSQLAction
    end
    object TTEGenerateModelMenuItem: TMenuItem
      Action = TTEGenerateModelAction
    end
    object TTESeparator02MenuItem: TMenuItem
      Caption = '-'
    end
    object TTEInstallSkillsMenuItem: TMenuItem
      Action = TTEInstallSkillsAction
    end
    object TTESeparator03MenuItem: TMenuItem
      Caption = '-'
    end
    object TTENewAPIRestMenuItem: TMenuItem
      Action = TTENewAPIRESTAction
    end
    object TTESeparator04MenuItem: TMenuItem
      Caption = '-'
    end
    object TTESettingsMenuItem: TMenuItem
      Action = TTESettingsAction
    end
    object TTESeparator05MenuItem: TMenuItem
      Caption = '-'
    end
    object TTEAboutMenuItem: TMenuItem
      Action = TTEAboutAction
    end
  end
end
