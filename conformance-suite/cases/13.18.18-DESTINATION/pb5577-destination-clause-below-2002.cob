      *>--- conformance-case
      *> id: pb5577-destination-clause-below-2002
      *> rules: [FMT-13.18.18.2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB5577 - the DESTINATION clause (ISO §2023:13.18.18;
      *> ISO/IEC 1989:2002 §13.16.17) is one of the validation-clauses,
      *> the VALIDATE facility's data description syntax and a COBOL-2002
      *> introduction. COBOL-85 has no such clause, so at --std 85 the
      *> entry is refused by name, the edition diagnostic COBOL0900 naming
      *> its introduction, as the DEFAULT clause is
      *> (cases/13.18.17-DEFAULT/pb5007-default-clause-below-2002).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5577DB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 IN-REC.
          05 IN-A     PIC X(2) DESTINATION IS OUT-A.
       01 OUT-A       PIC X(2).
       PROCEDURE DIVISION.
           DISPLAY "UNREACHABLE"
           STOP RUN.
