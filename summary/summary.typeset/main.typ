#import "template.typ": *
#show: setup

// Builds every chapter. For one chapter only: --input chapter=2
#let only = sys.inputs.at("chapter", default: "all")
#if only in ("all", "1") { include "chapters/chapter1.typ" }
#if only in ("all", "2") { include "chapters/chapter2.typ" }
#if only in ("all", "3a") { include "chapters/chapter3a.typ" }
#if only in ("all", "3b") { include "chapters/chapter3b.typ" }
#if only in ("all", "4") { include "chapters/chapter4.typ" }
#if only in ("all", "5") { include "chapters/chapter5.typ" }
