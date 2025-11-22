.PHONY: limpa rula
SHELL := bash
.DEFAULT_GOAL := rula

rula:
	pandoc  --standalone --from=docx --to=native --lua-filter=filtro.lua --wrap=none --output=out.native doc.docx

limpa:
	rm -rf out.*
