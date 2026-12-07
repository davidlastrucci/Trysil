program Demo;

uses
  Vcl.Forms,
  Demo.Config in 'Demo.Config.pas',
  Demo.Model in 'Demo.Model.pas',
  Demo.MainForm in 'Demo.MainForm.pas' {MainForm},
  Demo.EditDialog in 'Demo.EditDialog.pas' {EditDialog};

{$R *.res}

begin
  ReportMemoryLeaksOnShutdown := True;
  Application.Initialize;
  Application.MainFormOnTaskbar := True;
  Application.CreateForm(TMainForm, MainForm);
  Application.Run;
end.
