      *>--- conformance-case
      *> id: suite14-argument-currency-strings-differ
      *> rules: [GR-14.8.2.3.2-L2.2, 2014-SR-14.8.1.2.1-L2.2,
      *>    2002-SR-14.7.1.2.1-L2.2]
      *> flag: {kind: syntax, at: {from: 2002}, why: "the 2023 text
      *>    states the rule among its general rules of conformance"}
      *> control: suite14_argument_currency_strings_equal
      *> source-format: fixed
      *>---
      *> §2014:14.8.1.2.1 SRL2.2a: "Currency symbols match if and only
      *> if the corresponding currency strings are the same."
      *> The two PICTURE clauses are written alike, but the currency
      *> symbol stands for EUR in the program and for USD in the class,
      *> so they do not match.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W1WM3YK.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "EUR" WITH PICTURE SYMBOL "$".
       REPOSITORY.
           CLASS W1WM3YKC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE W1WM3YKC.
       01 R PIC $99.99.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE W1WM3YKC "NEW" RETURNING O
           MOVE 12 TO R
<<         INVOKE O "GIVE" USING R
           DISPLAY "BACK"
           STOP RUN.
       END PROGRAM W1WM3YK.
       IDENTIFICATION DIVISION.
       CLASS-ID. W1WM3YKC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "USD" WITH PICTURE SYMBOL "$".
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. GIVE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC $99.99.
       PROCEDURE DIVISION USING L.
       M-P.
           DISPLAY L.
       END METHOD GIVE.
       END OBJECT.
       END CLASS W1WM3YKC.
