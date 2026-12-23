      *>--- conformance-case
      *> id: pb7498_constant_length_of_container_local_refused
      *> rules: [GR-13.10.4-6, SR-8.4.6.2.1-p1, GR-8.4.6.2.2-p2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7498 - the twin of
      *> pb7498_constant_length_of_container_global: CW-NAME is a LOCAL
      *> name of the container, which "may be referenced only in the
      *> source element in which it is declared" (§2023:8.4.6.2.1 p1;
      *> §2002:8.4.5.1 p1), so INNER's constant entry names no data
      *> item it may reference and is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P7498L.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  CW-NAME         PIC X(5) VALUE "ABCDE".
       PROCEDURE DIVISION.
           CALL "INNER"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  C-LEN-N CONSTANT AS LENGTH OF CW-NAME.
       PROCEDURE DIVISION.
           DISPLAY C-LEN-N
           GOBACK.
       END PROGRAM INNER.
       END PROGRAM P7498L.
