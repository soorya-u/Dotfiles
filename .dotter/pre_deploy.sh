#!/bin/sh
# Rendered by dotter before it runs: fails the deploy if local.toml is missing variables.
# Only presence is checked here; values are never written into this script.
# Keep in step with pre_deploy.bat.
missing_count=0
has_work_flag=
has_languages=

missing() {
  [ "$missing_count" -eq 0 ] && echo "pre_deploy: required variables are missing:" >&2
  missing_count=$((missing_count + 1))
  echo "  - $1" >&2
}

{{#each this}}
{{#if (eq @key "has_work_github")}}
has_work_flag=1
{{/if}}
{{#if (eq @key "languages")}}
has_languages=1
{{/if}}
{{/each}}

{{#if dotter.packages.git}}
[ -n "$has_work_flag" ] || missing 'has_work_github  (true or false)'
{{#unless self.email}}
missing 'self.email       (personal git email)'
{{/unless}}
{{#unless self.ssh}}
missing 'self.ssh         (path to personal SSH private key)'
{{/unless}}
{{#if has_work_github}}
{{#unless self.id}}
missing 'self.id          (personal GitHub username)'
{{/unless}}
{{#unless work.email}}
missing 'work.email       (work git email)'
{{/unless}}
{{#unless work.ssh}}
missing 'work.ssh         (path to work SSH private key)'
{{/unless}}
{{#unless work.id}}
missing 'work.id          (work GitHub username)'
{{/unless}}
{{/if}}
{{else}}
{{#if dotter.packages.ssh}}
[ -n "$has_work_flag" ] || missing 'has_work_github  (true or false)'
{{#unless self.ssh}}
missing 'self.ssh         (path to personal SSH private key)'
{{/unless}}
{{#if has_work_github}}
{{#unless work.ssh}}
missing 'work.ssh         (path to work SSH private key)'
{{/unless}}
{{/if}}
{{/if}}
{{/if}}

{{#if dotter.packages.starship}}
[ -n "$has_languages" ] || missing 'languages        (list, e.g. nodejs and python)'
{{/if}}

{{#unless theme_name}}
missing 'theme            (include one .dotter/include/themes file and add theme to packages)'
{{/unless}}

[ "$missing_count" -eq 0 ] && exit 0
echo >&2
echo "Deploy stopped. Add the variables above under [variables] in .dotter/local.toml" >&2
echo "See .dotter/local.example.toml for the format." >&2
exit 1
