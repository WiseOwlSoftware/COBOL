      *>--- conformance-case
      *> id: r85-justified-alphanumeric-edited-item
      *> rules: [1985-SR-VI.5.6.3-3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §1985:VI.5.6.3 SR3: "The JUSTIFIED clause cannot be specified
      *> for any data item described as numeric or for which editing is
      *> specified."
      *> J is an alphanumeric edited item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OWN85JAE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  J PIC XX/XX JUSTIFIED RIGHT.
       PROCEDURE DIVISION.
       M.
           DISPLAY "RUN".
           STOP RUN.
