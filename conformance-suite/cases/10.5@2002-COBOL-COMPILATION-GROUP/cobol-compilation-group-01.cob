      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: g2002-sr-10-5-2-3-function-signatures-differ
      *> rules: [2002-SR-10.5.2-3]
      *> portable: unverified
      *>---
      *> §2002:10.5.2 SR3 - "the signatures of these two compilation
      *> units shall be the same." REFUSED leg: the prototype G2FN02
      *> returns PIC X and the definition G2FN02 (same externalized
      *> name) returns PIC X(2). §2002:8.13 puts "the description of the
      *> returning item of the source unit" in the signature, so the
      *> signatures differ and the group violates SR3 (a prohibiting
      *> syntax rule; it grants no form). Fails if the pair is accepted.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. G2FN02 IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC X.
       PROCEDURE DIVISION RETURNING R.
       END FUNCTION G2FN02.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. G2FN02.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC X(2).
       PROCEDURE DIVISION RETURNING R.
           MOVE "A" TO R.
           GOBACK.
       END FUNCTION G2FN02.
      *>--- test
      *> id: g2002-sr-10-5-2-3-function-signatures-same
      *> rules: [2002-SR-10.5.2-3]
      *> accept: [2002]
      *> portable: unverified
      *> main: yes
      *>---
      *> §2002:10.5.2 SR3 - "If a compilation group contains both a
      *> function definition and a function prototype definition with
      *> the same externalized name, the signatures of these two
      *> compilation units shall be the same." The signature is the
      *> external-repository information excluding the externalized
      *> name (§2002:8.13: "the description of the parameters" and "the
      *> description of the returning item of the source unit").
      *> ACCEPTED leg: prototype G2FN01 and definition G2FN01 both take
      *> USING PIC 9(2) and RETURN PIC 9(4), so the pair satisfies SR3
      *> and the group compiles (its refusal twin
      *> g2002-sr-10-5-2-3-function-signatures-differ changes only the
      *> returning PICTURE and must be refused). The definition computes
      *> L-R = L-X * 3; with W-X = 14 the call returns 42, MOVEd to
      *> W-R PIC 9(4) -> "R=0042". Fails if a matching pair is refused
      *> (SR3 applied to identical signatures) or if the invocation does
      *> not reach the in-group definition.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. G2FN01 IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-X PIC 9(2).
       01 L-R PIC 9(4).
       PROCEDURE DIVISION USING L-X RETURNING L-R.
       END FUNCTION G2FN01.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. G2FN01.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-X PIC 9(2).
       01 L-R PIC 9(4).
       PROCEDURE DIVISION USING L-X RETURNING L-R.
           COMPUTE L-R = L-X * 3.
           GOBACK.
       END FUNCTION G2FN01.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2CG01.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION G2FN01.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-X PIC 9(2) VALUE 14.
       01 W-R PIC 9(4).
       PROCEDURE DIVISION.
           MOVE FUNCTION G2FN01 (W-X) TO W-R.
           DISPLAY "R=" W-R.
           STOP RUN.
       END PROGRAM G2CG01.
      *>--- test
      *> id: g2-cg-method-cd-factory
      *> rules: [2002-SR-10.5.2-4]
      *> portable: unverified
      *>---
      *> §2002:10.5.2 SR4 - "The data division of a method in a class
      *> definition shall not contain a communication section." A factory
      *> method's data division carries a COMMUNICATION SECTION with an
      *> input CD; the compilation group must be refused at the
      *> COMMUNICATION SECTION header (the instance-method leg is
      *> g2-cg-method-cd-instance).
       IDENTIFICATION DIVISION.
       CLASS-ID. G2CGCF.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS G2CGCF.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. M1.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD CDIN FOR INPUT
           SYMBOLIC QUEUE IS QN
           MESSAGE COUNT IS MC.
       01 INREC PIC X(87).
       PROCEDURE DIVISION.
           EXIT METHOD.
       END METHOD M1.
       END FACTORY.
       END CLASS G2CGCF.
      *>--- test
      *> id: g2-cg-method-cd-instance
      *> rules: [2002-SR-10.5.2-4]
      *> portable: unverified
      *>---
      *> §2002:10.5.2 SR4 - "The data division of a method in a class
      *> definition shall not contain a communication section." An
      *> instance (OBJECT) method's data division carries a COMMUNICATION
      *> SECTION with an input CD; the compilation group must be refused at
      *> the COMMUNICATION SECTION header. The same CD in a program
      *> definition is accepted at 2002 (Annex A), so the refusal is the
      *> method placement, not the facility.
       IDENTIFICATION DIVISION.
       CLASS-ID. G2CGCI.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS G2CGCI.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. M1.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD CDIN FOR INPUT
           SYMBOLIC QUEUE IS QN
           MESSAGE COUNT IS MC.
       01 INREC PIC X(87).
       PROCEDURE DIVISION.
           EXIT METHOD.
       END METHOD M1.
       END OBJECT.
       END CLASS G2CGCI.
      *>--- test
      *> id: g2-cg-flag-directives
      *> rules: [2002-SR-10.5.2-6]
      *> accept: [2002]
      *> portable: unverified
      *> main: yes
      *>---
      *> §2002:10.5.2 SR6 - "Compiler directives may appear in a structured
      *> compilation group as specified in 7.2, Compiler directives." The
      *> 2002-only directives of 7.2 (FLAG-85, FLAG-NATIVE-ARITHMETIC) in a
      *> compilation group of two source units (a program prototype, which
      *> 10.5.2 SR1 puts first, then a program definition), each written
      *> where its own syntax rule places it: §2002:7.2.11.2 SR1 and
      *> §2002:7.2.12.2 SR1 "only between clauses in divisions other than
      *> the procedure division and only between statements in the
      *> procedure division". Fails if either directive is refused at a
      *> permitted place or disturbs the program: the output is the
      *> DISPLAYed values X=1, Y=2 and OK, in order. The flagging directives
      *> only enable warnings (§2002:7.2.11.3 GR1, §2002:7.2.12.3 GR1); no
      *> flagged construct is written, so the output is unchanged.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2CGPF IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P1 PIC X.
       PROCEDURE DIVISION USING P1.
       END PROGRAM G2CGPF.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2CGFD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9
       >>FLAG-85 ALL ON
           VALUE 1.
       01 Y PIC 9
       >>FLAG-NATIVE-ARITHMETIC ON
           VALUE 2.
       PROCEDURE DIVISION.
           DISPLAY "X=" X
       >>FLAG-85 ALL OFF
           DISPLAY "Y=" Y
       >>FLAG-NATIVE-ARITHMETIC OFF
           DISPLAY "OK"
           STOP RUN.
       END PROGRAM G2CGFD.
