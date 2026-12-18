# New project from a template

The Expert adds a **Trysil** category to **File > New > Other**, under the **Delphi** node. Each item of the category is a ready-made project that uses Trysil: pick one, fill in the wizard and the Expert creates the project and opens it in the IDE.

![The Trysil category in File > New > Other](images/new-project.png)

| Item | Project |
|---|---|
| Trysil Console Application | A console application: connection, context and a sample entity |
| Trysil VCL Application | A VCL application with `Trysil.Binding`: a list bound to the entities and a detail form |
| Trysil FMX Application | A FireMonkey application with `Trysil.Binding.Fmx`: a grid bound to the entities and a detail form |
| Trysil REST API | A REST API server with `Trysil.Http`: controllers, authentication and OpenAPI. See [Create a REST API](api-rest.md) |
| Trysil DUnitX Tests | A DUnitX test project on the chosen database |

The templates live in the public [TTemplates](https://github.com/TTContext/TTemplates) repository. The Expert reads the list of templates when the IDE starts, and downloads a template only when you click **Finish**, so an internet connection is required. A template added to the repository appears in the gallery the next time the IDE starts, without updating the Expert.

## The Trysil environment variable

The generated projects find Trysil through the `Trysil` environment variable: their search path is `$(Trysil)\$(Platform)\$(Config)`. When you pick an item, the Expert checks the variable first. If it is missing, or points to a folder that does not exist, a message tells you which `Lib` folder of Trysil to set in **Tools > Options > Environment Variables**. You can create the project anyway, but it does not compile until the variable is set and the IDE restarted.

## The wizard

Console, VCL, FMX and DUnitX use two pages of the wizard; the REST API uses more, described in [Create a REST API](api-rest.md).

### Project

| Field | Meaning |
|---|---|
| Directory | Folder of the new project, as a full path (for example `C:\Dev\MyApp`). It must be empty or not exist yet |
| Project name | Name of the `.dproj` and prefix of the project units |

The button next to **Project name** picks both with a save dialog.

### Database

The connection of the application: database type, host, port, user name, password and database name. SQLite is proposed, with `<Project name>.db` as the database name; with another database type the name is left empty.

Host, user name and password are not used by SQLite; the port is used only by MariaDB, Oracle and PostgreSQL.

Click **Finish**: the Expert downloads the template, generates the project and opens it.

## What is generated

Console, VCL, FMX and DUnitX share the same base: a `Persons` table with its entity, and a unit that holds the connection.

```
MyApp\
  MyApp.dproj
  MyApp.dpr
  MyApp.Connection.pas      connection registered with the values of the wizard
  MyApp.Model.Person.pas    the TPerson entity
  MyApp.*.pas               the units of the template
  SQL\                      scripts of the Persons table (not with SQLite)
```

- `MyApp.Connection.pas` uses the driver unit of the database you chose, and keeps the values of the wizard in constants: change them there when the database moves.
- With **SQLite** the application creates the database file next to the executable the first time it runs, with the `Persons` table and ten sample persons. There is no `SQL` folder.
- With **any other database** the `SQL` folder holds two scripts for that database: `<Type>.sql` creates the table and its sequence, `<Type>.Data.sql` inserts the sample persons. Run them before starting the application.
- With **SQL Server** the connection trusts the certificate of the server, because the ODBC Driver 18 for SQL Server encrypts the connection and checks the certificate by default.

The units of each template:

| Template | Units |
|---|---|
| Console | `Main`: inserts a person and prints the list |
| VCL | `Persistence` (connection and context), `MainForm` (a `TListView` bound with `[TBindColumn]`; New, Edit, Delete), `PersonForm` (the fields bound with `[TBind]`; **OK** saves) |
| FMX | the same as VCL, with a `TStringGrid` and `TTFmxStringGridBinding<T>` |
| DUnitX | `Persistence` and `Tests.Person`: a fixture with two tests, each in a transaction rolled back at the end, so the database is left as it was |

The projects target Win32 and Win64. The DUnitX project also needs the `$(DUnitX)` variable of the IDE in its search path, as every DUnitX project does.
