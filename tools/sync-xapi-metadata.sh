#! /usr/bin/env bash
# Emit a table of opam file and where to download it. This can be used
# to update Opam files to the version in a code repository

XAPI="xapi-project"
XSER="xenserver"

MAP="\
oxenstored                $XAPI/oxenstored
xapi-plugin               $XAPI/ocaml-xapi-plugin
xenctrl                   $XAPI/xenctrl
xenmmap                   $XAPI/xenctrl"

echo "$MAP" | while read -r name repo; do
  opam_file="packages/$name/$name.master/opam"
  url_source="\
url {
  src: \"https://github.com/$repo/archive/master.tar.gz\"
}"

  old="https://raw.githubusercontent.com/$repo/master/$name.opam"
  new="https://raw.githubusercontent.com/$repo/master/opam/$name.opam"

  echo synching $name ...
  curl -s -f -L "$new" > "$opam_file" || curl -s -S -L "$old" > "$opam_file"

  # do not add the field if it's already in the opam file
  if ! grep -Fq "url {" "$opam_file"; then
    echo "$url_source" >> "$opam_file"
  fi
done
