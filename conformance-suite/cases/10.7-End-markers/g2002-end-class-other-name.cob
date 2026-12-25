      *>--- conformance-case
      *> id: g2002-end-class-other-name
      *> rules: [SR-10.7.3-4, 2014-SR-10.7.2-4]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: g2002-end-class-other-name-control
      *> source-format: fixed
      *>---
      *> §2023:10.7.3 SR4 - "shall be identical to the object-class-name
      *> declared in the corresponding CLASS-ID paragraph": the end
      *> marker of the class ENDCLA names ENDCLX.
       IDENTIFICATION DIVISION.
       CLASS-ID. ENDCLAB.
<<     END CLASS ENDCLX.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ENDCLMB.
       PROCEDURE DIVISION.
           STOP RUN.
       END PROGRAM ENDCLMB.
