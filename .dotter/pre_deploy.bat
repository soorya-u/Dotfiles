@echo off
rem Rendered by dotter before it runs: fails the deploy if local.toml is missing variables.
rem Only presence is checked here; values are never written into this script.
set "MISSING="
set "HAS_WORK_FLAG="
set "HAS_LANGUAGES="
{{#each this}}
{{#if (eq @key "has_work_github")}}
set "HAS_WORK_FLAG=1"
{{/if}}
{{#if (eq @key "languages")}}
set "HAS_LANGUAGES=1"
{{/if}}
{{/each}}

{{#if dotter.packages.git}}
if not defined HAS_WORK_FLAG call :missing "has_work_github  (true or false)"
{{#unless self.email}}
call :missing "self.email       (personal git email)"
{{/unless}}
{{#unless self.ssh}}
call :missing "self.ssh         (path to personal SSH private key)"
{{/unless}}
{{#if has_work_github}}
{{#unless self.id}}
call :missing "self.id          (personal GitHub username)"
{{/unless}}
{{#unless work.email}}
call :missing "work.email       (work git email)"
{{/unless}}
{{#unless work.ssh}}
call :missing "work.ssh         (path to work SSH private key)"
{{/unless}}
{{#unless work.id}}
call :missing "work.id          (work GitHub username)"
{{/unless}}
{{/if}}
{{else}}
{{#if dotter.packages.ssh}}
if not defined HAS_WORK_FLAG call :missing "has_work_github  (true or false)"
{{#unless self.ssh}}
call :missing "self.ssh         (path to personal SSH private key)"
{{/unless}}
{{#if has_work_github}}
{{#unless work.ssh}}
call :missing "work.ssh         (path to work SSH private key)"
{{/unless}}
{{/if}}
{{/if}}
{{/if}}

{{#if dotter.packages.starship}}
if not defined HAS_LANGUAGES call :missing "languages        (list, e.g. nodejs and python)"
{{/if}}

{{#unless theme_name}}
call :missing "theme            (include one .dotter/include/themes file and add theme to packages)"
{{/unless}}

if not defined MISSING exit /b 0
>&2 echo.
>&2 echo Deploy stopped. Add the variables above under [variables] in .dotter\local.toml
>&2 echo See .dotter\local.example.toml for the format.
exit /b 1

:missing
if not defined MISSING >&2 echo pre_deploy: required variables are missing:
set "MISSING=1"
>&2 echo   - %~1
exit /b 0
