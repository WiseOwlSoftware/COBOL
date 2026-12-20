      *>--- conformance-case
      *> id: pb7420-define-reserved-word
      *> rules: [SR-8.3.2.1-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7420 - a compilation-variable-name is a user-defined
      *> word (8.3.2.2.3), and "Reserved words shall not be used as
      *> user-defined words or system-names" (8.3.2.1 SR1). ADD is
      *> reserved in every edition, so >>DEFINE ADD is refused where it is
      *> written (COBOL0901), and the >>IF that names the refused variable
      *> adds nothing. A compiler that accepts the DEFINE fails.
       >>DEFINE ADD AS 1
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7420DA.
       PROCEDURE DIVISION.
       MAIN-PARAGRAPH.
       >>IF ADD = 1
           DISPLAY "DEBUG ON"
       >>END-IF
           STOP RUN.
