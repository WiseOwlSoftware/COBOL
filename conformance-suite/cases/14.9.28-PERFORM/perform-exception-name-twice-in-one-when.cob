      *>--- conformance-case
      *> id: perform-exception-name-twice-in-one-when
      *> rules: [SR-14.9.28.3-15]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: perform-exception-name-twice-in-one-when-control
      *> source-format: fixed
      *>---
      *> §2023:14.9.28.3 SR15: "All instances of an exception-name
      *> shall be specified only once in a format 3 PERFORM statement
      *> unless done so in conjunction with different file-names." Both
      *> instances of EC-SIZE stand in one WHEN phrase.
      *> Fails if the WHEN phrases are compared with each other and not
      *> the names within one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PFXTW.
       PROCEDURE DIVISION.
       MAIN-PARA.
           PERFORM
               DISPLAY "BODY"
<<         WHEN EC-SIZE EC-SIZE
               DISPLAY "A"
           END-PERFORM
           DISPLAY "DONE"
           STOP RUN.
