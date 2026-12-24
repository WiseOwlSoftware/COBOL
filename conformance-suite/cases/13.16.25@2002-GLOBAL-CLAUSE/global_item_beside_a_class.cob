      *>--- conformance-case
      *> id: global_item_beside_a_class
      *> rules: [2002-SR-13.16.25.2-4]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> §2002:13.16.25.2 SR4 forbids the clause in a factory
      *> definition, an instance definition and a method. A program
      *> in the same compilation group as a class may have it: the
      *> contained program uses G and the constant GC of the
      *> program that contains it, and the class has an item of the
      *> same name G, which is its own.
      *> Lines: the contained program shows PROG and 7, changes G,
      *> invokes the class, which shows its own G, FACT, and the
      *> program then shows G changed: NEWG.
      *> Fails if the clause is refused in a program because a
      *> class is there, or if the global item and the class's are
      *> one.
       IDENTIFICATION DIVISION.
       CLASS-ID. GLBCLS.
       IDENTIFICATION DIVISION.
       FACTORY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G PIC X(4) VALUE "FACT".
       PROCEDURE DIVISION.
       METHOD-ID. SHOW-G.
       PROCEDURE DIVISION.
       SHOW-PARA.
           DISPLAY "CLASS " G
           EXIT METHOD.
       END METHOD SHOW-G.
       END FACTORY.
       END CLASS GLBCLS.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GLBOUT.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS GLBCLS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G PIC X(4) VALUE "PROG" GLOBAL.
       01  GC CONSTANT IS GLOBAL AS "7".
       PROCEDURE DIVISION.
       MAIN-PARA.
           CALL "GLBIN"
           INVOKE GLBCLS "SHOW-G"
           DISPLAY "PROGRAM " G
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GLBIN.
       PROCEDURE DIVISION.
       SUB-PARA.
           DISPLAY "CONTAINED " G " " GC
           MOVE "NEWG" TO G
           EXIT PROGRAM.
       END PROGRAM GLBIN.
       END PROGRAM GLBOUT.
