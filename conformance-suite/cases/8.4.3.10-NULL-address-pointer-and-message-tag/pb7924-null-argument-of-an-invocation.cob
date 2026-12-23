      *>--- conformance-case
      *> id: pb7924-null-argument-of-an-invocation
      *> rules: [SR-8.4.3.10.3-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> ISO §2023:8.4.3.10.3 SR1 a) (§2002:8.4.2.10.2 SR1 a))
      *> admits the predefined address NULL as an argument of a
      *> method invocation, and a formal parameter of class pointer
      *> or object receives it. Each method tells a null
      *> argument from another, so the INVOKE statements BY CONTENT,
      *> BY VALUE and with no phrase and the inline invocations all
      *> return "NULL", and the pointer P, which is set, "SET".
       IDENTIFICATION DIVISION.
       CLASS-ID. PB7924KA.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. TKPTR.
       DATA DIVISION.
       LINKAGE SECTION.
       01  A USAGE POINTER.
       01  R PIC X(4).
       PROCEDURE DIVISION USING A RETURNING R.
           IF A = NULL
               MOVE "NULL" TO R
           ELSE
               MOVE "SET" TO R
           END-IF.
       END METHOD TKPTR.
       IDENTIFICATION DIVISION.
       METHOD-ID. TKVAL.
       DATA DIVISION.
       LINKAGE SECTION.
       01  A USAGE POINTER.
       01  R PIC X(4).
       PROCEDURE DIVISION USING BY VALUE A RETURNING R.
           IF A = NULL
               MOVE "NULL" TO R
           ELSE
               MOVE "SET" TO R
           END-IF.
       END METHOD TKVAL.
       IDENTIFICATION DIVISION.
       METHOD-ID. TKOBJ.
       DATA DIVISION.
       LINKAGE SECTION.
       01  A USAGE OBJECT REFERENCE PB7924KA.
       01  R PIC X(4).
       PROCEDURE DIVISION USING A RETURNING R.
           IF A = NULL
               MOVE "NULL" TO R
           ELSE
               MOVE "SET" TO R
           END-IF.
       END METHOD TKOBJ.
       END FACTORY.
       END CLASS PB7924KA.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7924PA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB7924KA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  K USAGE OBJECT REFERENCE FACTORY OF PB7924KA.
       01  P USAGE POINTER.
       01  R PIC X(4).
       01  X PIC X.
       PROCEDURE DIVISION.
           SET K TO PB7924KA
           SET P TO ADDRESS OF X
           INVOKE K "TKPTR" USING BY CONTENT NULL RETURNING R
           DISPLAY "CONTENT " R
           INVOKE K "TKPTR" USING NULL RETURNING R
           DISPLAY "BARE    " R
           INVOKE K "TKVAL" USING BY VALUE NULL RETURNING R
           DISPLAY "VALUE   " R
           INVOKE K "TKOBJ" USING BY CONTENT NULL RETURNING R
           DISPLAY "OBJECT  " R
           MOVE K :: "TKPTR" (NULL) TO R
           DISPLAY "INLINE  " R
           MOVE K :: "TKOBJ" (NULL) TO R
           DISPLAY "INLINEO " R
           INVOKE K "TKPTR" USING BY CONTENT P RETURNING R
           DISPLAY "POINTER " R
           STOP RUN.
       END PROGRAM PB7924PA.
