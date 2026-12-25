      *>--- conformance-case
      *> id: program-address-zero-length-national-literal
      *> rules: [2014-SR-8.4.2.13.2-2, SR-8.4.3.13.3-2]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: program-address-zero-length-national-literal-control
      *> source-format: fixed
      *>---
      *> §2023:8.4.3.13.3 SR2 (§2014:8.4.2.13.2 SR2): "Literal-1 shall
      *> be an alphanumeric or national literal whose length is not
      *> zero."
      *> N"" is a national literal of length zero. The control names a
      *> program of the run unit in a national literal. Fails if only
      *> an alphanumeric literal is tested for its length.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PADNZM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PP USAGE PROGRAM-POINTER.
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         SET PP TO ADDRESS OF PROGRAM N""
           CALL PP
           STOP RUN.
       END PROGRAM PADNZM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PADNZS.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "CALLED"
           GOBACK.
       END PROGRAM PADNZS.
