      *>--- conformance-case
      *> id: GR-8_8_4_2_15-p2
      *> rules: [GR-8.8.4.2.15-p2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:8.8.4.2.15. Object references: the same object and two different objects.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OBJCMP-S8.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OBJ-1 USAGE OBJECT REFERENCE.
       01 OBJ-2 USAGE OBJECT REFERENCE.
       01 OBJ-3 USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION.
           INVOKE BASE "New" RETURNING OBJ-1
           SET OBJ-2 TO OBJ-1
           INVOKE BASE "New" RETURNING OBJ-3
           IF OBJ-1 = OBJ-2
               DISPLAY "SAME"
           ELSE
               DISPLAY "NOT SAME"
           END-IF
           IF OBJ-1 = OBJ-3
               DISPLAY "SAME"
           ELSE
               DISPLAY "NOT SAME"
           END-IF
           STOP RUN.
