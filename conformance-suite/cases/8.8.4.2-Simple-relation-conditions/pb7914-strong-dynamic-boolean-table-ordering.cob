      *>--- conformance-case
      *> id: pb7914-strong-dynamic-boolean-table-ordering
      *> rules: [SR-8.8.4.2.3-4]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7914. The refusal beside
      *> pb7914_strong_group_dynamic_table: §2023:8.8.4.2.3 SR4
      *> (§2014:8.8.4.1.1.2 SR4), "Strongly-typed group items that
      *> contain elementary items of class boolean", among others,
      *> "may be compared only for equality or inequality", and the
      *> elements of an OCCURS DYNAMIC table are such elementary
      *> items.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7914E.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B TYPEDEF STRONG.
          05 BE PIC 1(2) OCCURS DYNAMIC FROM 0 TO 5.
       01 B1 TYPE B.
       01 B2 TYPE B.
       PROCEDURE DIVISION.
           IF B1 > B2 DISPLAY "NO" END-IF
           STOP RUN.
