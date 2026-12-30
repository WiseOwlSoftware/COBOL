- **D-DIRECTIVE-WORD-LIST — four option words of the FLAG directives may name a compilation variable.** §2023:8.12 lists the
  compiler-directive words, and a compilation variable "shall not be the same as a compiler-directive word" (§2023:7.3.11.3
  SR1). The formats of the directives use four words that the list lacks: `EC-PROGRAM-EXCEPTIONS`, `RANGE-EXCEPTION-FOR-INDEX`
  and `TERMINATE-WITH-VARYING` of FLAG-02, and `NUM-ED-ZERO-FIGCONST` of FLAG-14. Wise Owl COBOL takes the list as printed:
  `>>DEFINE TERMINATE-WITH-VARYING AS 1` is accepted, and a listed word is refused (COBOL2650). The two uses cannot be
  confused, because an option word is read only in its own directive, so refusing source that the list permits would serve
  nobody.
  <!--maintainers: Pinned by `conformance:wiseowl/cases/7.3.11-DEFINE/define_a_flag_option_word_outside_the_list`. -->
