      *>--- conformance-case
      *> id: r85-picture-lowercase-currency-symbol
      *> rules: [1985-SR-VI.5.9.3-3]
      *> flag: {kind: syntax, at: [85]}
      *> control: r85-picture-lowercase-currency-symbol-control
      *> source-format: fixed
      *>---
      *> §1985:VI.5.9.3 SR3: "The lowercase letters corresponding to
      *> the uppercase letters representing the PICTURE symbols A, B,
      *> P, S, V, X, Z, CR, and DB are equivalent to their uppercase
      *> representations in a PICTURE character-string. All other
      *> lowercase letters are not equivalent to their corresponding
      *> uppercase representations."
      *> The CURRENCY SIGN clause makes the uppercase F the currency
      *> symbol; the lowercase f of the character-string is no symbol.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P85LOWF.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "F".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  W PIC ff9.
       PROCEDURE DIVISION.
       P1.
           MOVE 5 TO W.
           DISPLAY "[" W "]".
           STOP RUN.
