      *>--- conformance-case
      *> id: suite14_invoke_reference_receives
      *> rules: [SR-14.9.23.3-20, 2014-SR-14.9.22.2-20,
      *>    2002-SR-14.8.22.2-19]
      *> accept: {from: 2002}
      *> requires: [A.4.10]
      *> source-format: fixed
      *>---
      *> §2014:14.9.22.2 SR20: "If identifier-3 does not reference an
      *> address-identifier, identifier-3 is a receiving operand."
      *> Identifier-3 is the argument of the BY REFERENCE phrase.
      *> The legal side: each argument is an item that may be a
      *> receiving operand, and it receives. The method stores into its
      *> formal parameter, which "occupies the same storage area as the
      *> argument" (§2014:14.2.3 GR8): 1, an elementary item with the
      *> BY REFERENCE phrase; 2, one without it, where it is assumed
      *> (§2014:14.9.22.3 GR6); 3, one occurrence of a table, whose
      *> neighbours stay; 4, an item BY CONTENT, which is a sending
      *> operand and stays.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14IRFM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS S14IRFC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  O USAGE OBJECT REFERENCE S14IRFC.
       01  A PIC X(3) VALUE "AAA".
       01  B PIC X(3) VALUE "BBB".
       01  TB VALUE "CCCDDDEEE".
           05  T PIC X(3) OCCURS 3 TIMES.
       01  D PIC X(3) VALUE "GGG".
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE S14IRFC "NEW" RETURNING O
           INVOKE O "FILL-IT" USING BY REFERENCE A
           DISPLAY "1 " A
           INVOKE O "FILL-IT" USING B
           DISPLAY "2 " B
           INVOKE O "FILL-IT" USING BY REFERENCE T (2)
           DISPLAY "3 " TB
           INVOKE O "FILL-IT" USING BY CONTENT D
           DISPLAY "4 " D
           STOP RUN.
       END PROGRAM S14IRFM.

       IDENTIFICATION DIVISION.
       CLASS-ID. S14IRFC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. FILL-IT.
       DATA DIVISION.
       LINKAGE SECTION.
       01  P PIC X(3).
       PROCEDURE DIVISION USING BY REFERENCE P.
       MAIN-P.
           MOVE "xyz" TO P.
       END METHOD FILL-IT.
       END OBJECT.
       END CLASS S14IRFC.
