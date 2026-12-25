      *>--- conformance-case
      *> id: 2002-GR-8_2-p8
      *> rules: [2002-GR-8.2-p8, 2014-GR-8.2-T1.7, 2002-GR-8.2-T1.7]
      *> accept: [2002, 2014]
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2002:8.2 p8: "Execution of a SET statement specifying a
      *> locale-name as the sending operand sets the current runtime
      *> locale for the specified locale categories to the locale
      *> associated with that locale-name in the LOCALE clause of the
      *> SPECIAL-NAMES paragraph." and "The SET statement can be used
      *> to save information about the current locale so that the
      *> particular locale can later be made current by using another
      *> SET statement."
      *> The harness promises that L1 and L2 write a time differently.
      *> With all categories set to L1 and then to L2 the time is that
      *> of the locale named, and after L1 is saved, L2 set and the
      *> saved locale set again it is L1's. A SET that does nothing,
      *> or a saved locale that is not kept, shows the other time.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOCSET.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE L1 IS SUITE-LOCALE
           LOCALE L2 IS SUITE-OTHER-LC-TIME.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  P     USAGE POINTER.
       01  T1    PIC X(40).
       01  T2    PIC X(40).
       01  T-NOW PIC X(40).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE FUNCTION LOCALE-TIME ("134507" L1) TO T1
           MOVE FUNCTION LOCALE-TIME ("134507" L2) TO T2
           IF T1 = T2 DISPLAY "THE LOCALES AGREE" END-IF
           SET LOCALE LC_ALL TO L2
           PERFORM SHOW-LOCALE
           SET LOCALE LC_ALL TO L1
           PERFORM SHOW-LOCALE
           SET P TO LOCALE LC_ALL
           SET LOCALE LC_ALL TO L2
           PERFORM SHOW-LOCALE
           SET LOCALE LC_ALL TO P
           PERFORM SHOW-LOCALE
           STOP RUN.
       SHOW-LOCALE.
           MOVE FUNCTION LOCALE-TIME ("134507") TO T-NOW
           EVALUATE TRUE
               WHEN T-NOW = T1 DISPLAY "L1"
               WHEN T-NOW = T2 DISPLAY "L2"
               WHEN OTHER DISPLAY "NEITHER"
           END-EVALUATE.
