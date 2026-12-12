      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: g2cfg02_contained_inherit
      *> rules: [2002-GR-12.2.3-1]
      *> accept: [2002]
      *> portable: unverified
      *> main: yes
      *>---
      *> §2002:12.2.3 GR1 - "The entries explicitly or implicitly
      *> specified in the configuration section of a source unit that
      *> contains other source units apply to each directly or
      *> indirectly contained source unit."  cite.py --check -> OK
      *> §2002:12.2.2 SR1 - "The configuration section shall not be
      *> specified in a program that is contained within another
      *> program" (cite.py OK): inheritance is the only route of these
      *> entries into G2CFG02I (directly contained) and G2CFG02J
      *> (indirectly contained).
      *> THE 2002 REACH: every paragraph of the container - SOURCE-
      *> COMPUTER WITH DEBUGGING MODE (a 2002-only entry;
      *> §2002:12.2.4.3 GR1 and GR4, cite.py OK), OBJECT-COMPUTER
      *> PROGRAM COLLATING SEQUENCE, SPECIAL-NAMES ALPHABET and
      *> DECIMAL-POINT IS COMMA, REPOSITORY FUNCTION ALL INTRINSIC.
      *> DERIVATION OF THE EXPECTED OUTPUT:
      *>   OUTER, OUTER DEBUG - the container's own debugging line is
      *>   compiled (§2002:12.2.4.3 GR4).
      *>   I1/J1 DP 2,5 / 3,5 - inherited DECIMAL-POINT IS COMMA
      *>   (§2002:12.2.6.3 GR14a/b).
      *>   I1/J1 PCS REV - inherited collating sequence REV, "B" before
      *>   "A" (§2002:12.2.5.3 GR9; §2002:12.2.6.3 GR7k.2).
      *>   I1/J1 FN IN / JN - inherited FUNCTION ALL INTRINSIC
      *>   (§2002:12.2.7.3 GR13).
      *>   I1 DEBUG, J1 DEBUG, J1 FLOAT DEBUG - the inherited DEBUGGING
      *>   MODE compiles the contained units' fixed D and floating >>D
      *>   debugging lines (§2002:6.1.2: >>D is "a debugging line when
      *>   followed by at least one space character", cite.py OK).
      *> EACH LEG CAN FAIL: an entry not inherited prints 2.5/3.5, PCS
      *> NATIVE, refuses UPPER-CASE, or drops a DEBUG line; an
      *> inheritance that stops at the direct containee fails only the
      *> J1 lines.
      *> The obsolete-element warnings COBOL0903 (debugging lines,
      *> DEBUGGING MODE) do not fail the case.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2CFG02.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. G2-COMPUTER WITH DEBUGGING MODE.
       OBJECT-COMPUTER. G2-COMPUTER
           PROGRAM COLLATING SEQUENCE IS REV.
       SPECIAL-NAMES.
           ALPHABET REV IS "B" "A"
           DECIMAL-POINT IS COMMA.
       REPOSITORY.
           FUNCTION ALL INTRINSIC.
       PROCEDURE DIVISION.
           DISPLAY "OUTER"
      D    DISPLAY "OUTER DEBUG"
           CALL "G2CFG02I"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2CFG02I.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N  PIC 9V9 VALUE 2,5.
       01 ED PIC 9,9.
       01 XA PIC X VALUE "A".
       PROCEDURE DIVISION.
           MOVE N TO ED
           DISPLAY "I1 DP " ED
           IF XA > "B"
               DISPLAY "I1 PCS REV"
           ELSE
               DISPLAY "I1 PCS NATIVE"
           END-IF
           DISPLAY "I1 FN " UPPER-CASE("in")
      D    DISPLAY "I1 DEBUG"
           CALL "G2CFG02J"
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2CFG02J.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N  PIC 9V9 VALUE 3,5.
       01 ED PIC 9,9.
       01 XA PIC X VALUE "A".
       PROCEDURE DIVISION.
           MOVE N TO ED
           DISPLAY "J1 DP " ED
           IF XA > "B"
               DISPLAY "J1 PCS REV"
           ELSE
               DISPLAY "J1 PCS NATIVE"
           END-IF
           DISPLAY "J1 FN " UPPER-CASE("jn")
      D    DISPLAY "J1 DEBUG"
           >>D DISPLAY "J1 FLOAT DEBUG"
           GOBACK.
       END PROGRAM G2CFG02J.
       END PROGRAM G2CFG02I.
       END PROGRAM G2CFG02.
      *>--- test
      *> id: g2-configuration-section-in-contained-program
      *> rules: [2002-SR-12.2.2-1]
      *> portable: unverified
      *>---
      *> §2002:12.2.2 SR1 - "The configuration section shall not be
      *> specified in a program that is contained within another
      *> program." G2CFGI is contained in G2CFG01 and writes a
      *> CONFIGURATION SECTION header with no paragraph: every paragraph
      *> of §2002:12.2.1 is optional, so the header alone is the
      *> configuration section, and the refusal must key on the section
      *> in a contained program, not on any paragraph. Everything else
      *> is valid at 2002 (the outermost program has none), so SR1 is
      *> the only reason to refuse.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2CFG01.
       PROCEDURE DIVISION.
           CALL "G2CFGI"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2CFGI.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       PROCEDURE DIVISION.
           DISPLAY "IN"
           GOBACK.
       END PROGRAM G2CFGI.
       END PROGRAM G2CFG01.
      *>--- test
      *> id: g2-configuration-section-in-method
      *> rules: [2002-SR-12.2.2-2]
      *> portable: unverified
      *>---
      *> §2002:12.2.2 SR2 - "The configuration section shall not be
      *> specified in a method definition." Method M of class G2CFGM
      *> writes ENVIRONMENT DIVISION and a bare CONFIGURATION SECTION
      *> header (every §2002:12.2.1 paragraph is optional, so the header
      *> alone is the section). The class definition's own configuration
      *> section (its REPOSITORY) is permitted, so SR2 in the method is
      *> the only reason to refuse.
       IDENTIFICATION DIVISION.
       CLASS-ID. G2CFGM INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. M.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       PROCEDURE DIVISION.
           CONTINUE.
       END METHOD M.
       END OBJECT.
       END CLASS G2CFGM.
      *>--- test
      *> id: g2cfg01_factory_source_computer
      *> rules: [2002-SR-12.2.2-3]
      *> portable: unverified
      *>---
      *> §2002:12.2.2 SR3 - "The SOURCE-COMPUTER, OBJECT-COMPUTER, and
      *> REPOSITORY paragraphs shall not be specified in a factory
      *> definition or an instance definition."
      *>   cite.py --check "§2002:12.2.2 SR3" "The SOURCE-COMPUTER,
      *>   OBJECT-COMPUTER, and REPOSITORY paragraphs shall not be
      *>   specified in a factory definition or an instance
      *>   definition" -> OK
      *> The arm exercised: the SOURCE-COMPUTER paragraph
      *> in the factory definition's own
      *> configuration section (line 27). The class definition
      *> itself is legal 2002 source (the same class with the paragraph
      *> moved to the class definition's own configuration section
      *> compiles clean at --std 2002), so the one diagnosis is SR3.
      *> The six pairs of paragraph and definition are g2cfg01..06.
       IDENTIFICATION DIVISION.
       CLASS-ID. G2CFG01.
       IDENTIFICATION DIVISION.
       FACTORY.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. X.
       END FACTORY.
       END CLASS G2CFG01.
      *>--- test
      *> id: g2cfg02_factory_object_computer
      *> rules: [2002-SR-12.2.2-3]
      *> portable: unverified
      *>---
      *> §2002:12.2.2 SR3 - "The SOURCE-COMPUTER, OBJECT-COMPUTER, and
      *> REPOSITORY paragraphs shall not be specified in a factory
      *> definition or an instance definition."
      *>   cite.py --check "§2002:12.2.2 SR3" "The SOURCE-COMPUTER,
      *>   OBJECT-COMPUTER, and REPOSITORY paragraphs shall not be
      *>   specified in a factory definition or an instance
      *>   definition" -> OK
      *> The arm exercised: the OBJECT-COMPUTER paragraph
      *> in the factory definition's own
      *> configuration section (line 27). The class definition
      *> itself is legal 2002 source (the same class with the paragraph
      *> moved to the class definition's own configuration section
      *> compiles clean at --std 2002), so the one diagnosis is SR3.
      *> The six pairs of paragraph and definition are g2cfg01..06.
       IDENTIFICATION DIVISION.
       CLASS-ID. G2CFG02.
       IDENTIFICATION DIVISION.
       FACTORY.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. X.
       END FACTORY.
       END CLASS G2CFG02.
      *>--- test
      *> id: g2cfg03_factory_repository
      *> rules: [2002-SR-12.2.2-3]
      *> portable: unverified
      *>---
      *> §2002:12.2.2 SR3 - "The SOURCE-COMPUTER, OBJECT-COMPUTER, and
      *> REPOSITORY paragraphs shall not be specified in a factory
      *> definition or an instance definition."
      *>   cite.py --check "§2002:12.2.2 SR3" "The SOURCE-COMPUTER,
      *>   OBJECT-COMPUTER, and REPOSITORY paragraphs shall not be
      *>   specified in a factory definition or an instance
      *>   definition" -> OK
      *> The arm exercised: the REPOSITORY paragraph
      *> in the factory definition's own
      *> configuration section (line 27). The class definition
      *> itself is legal 2002 source (the same class with the paragraph
      *> moved to the class definition's own configuration section
      *> compiles clean at --std 2002), so the one diagnosis is SR3.
      *> The six pairs of paragraph and definition are g2cfg01..06.
       IDENTIFICATION DIVISION.
       CLASS-ID. G2CFG03.
       IDENTIFICATION DIVISION.
       FACTORY.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
       END FACTORY.
       END CLASS G2CFG03.
      *>--- test
      *> id: g2cfg04_instance_source_computer
      *> rules: [2002-SR-12.2.2-3]
      *> portable: unverified
      *>---
      *> §2002:12.2.2 SR3 - "The SOURCE-COMPUTER, OBJECT-COMPUTER, and
      *> REPOSITORY paragraphs shall not be specified in a factory
      *> definition or an instance definition."
      *>   cite.py --check "§2002:12.2.2 SR3" "The SOURCE-COMPUTER,
      *>   OBJECT-COMPUTER, and REPOSITORY paragraphs shall not be
      *>   specified in a factory definition or an instance
      *>   definition" -> OK
      *> The arm exercised: the SOURCE-COMPUTER paragraph
      *> in the instance (OBJECT) definition's own
      *> configuration section (line 27). The class definition
      *> itself is legal 2002 source (the same class with the paragraph
      *> moved to the class definition's own configuration section
      *> compiles clean at --std 2002), so the one diagnosis is SR3.
      *> The six pairs of paragraph and definition are g2cfg01..06.
       IDENTIFICATION DIVISION.
       CLASS-ID. G2CFG04.
       IDENTIFICATION DIVISION.
       OBJECT.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. X.
       END OBJECT.
       END CLASS G2CFG04.
      *>--- test
      *> id: g2cfg05_instance_object_computer
      *> rules: [2002-SR-12.2.2-3]
      *> portable: unverified
      *>---
      *> §2002:12.2.2 SR3 - "The SOURCE-COMPUTER, OBJECT-COMPUTER, and
      *> REPOSITORY paragraphs shall not be specified in a factory
      *> definition or an instance definition."
      *>   cite.py --check "§2002:12.2.2 SR3" "The SOURCE-COMPUTER,
      *>   OBJECT-COMPUTER, and REPOSITORY paragraphs shall not be
      *>   specified in a factory definition or an instance
      *>   definition" -> OK
      *> The arm exercised: the OBJECT-COMPUTER paragraph
      *> in the instance (OBJECT) definition's own
      *> configuration section (line 27). The class definition
      *> itself is legal 2002 source (the same class with the paragraph
      *> moved to the class definition's own configuration section
      *> compiles clean at --std 2002), so the one diagnosis is SR3.
      *> The six pairs of paragraph and definition are g2cfg01..06.
       IDENTIFICATION DIVISION.
       CLASS-ID. G2CFG05.
       IDENTIFICATION DIVISION.
       OBJECT.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. X.
       END OBJECT.
       END CLASS G2CFG05.
      *>--- test
      *> id: g2cfg06_instance_repository
      *> rules: [2002-SR-12.2.2-3]
      *> portable: unverified
      *>---
      *> §2002:12.2.2 SR3 - "The SOURCE-COMPUTER, OBJECT-COMPUTER, and
      *> REPOSITORY paragraphs shall not be specified in a factory
      *> definition or an instance definition."
      *>   cite.py --check "§2002:12.2.2 SR3" "The SOURCE-COMPUTER,
      *>   OBJECT-COMPUTER, and REPOSITORY paragraphs shall not be
      *>   specified in a factory definition or an instance
      *>   definition" -> OK
      *> The arm exercised: the REPOSITORY paragraph
      *> in the instance (OBJECT) definition's own
      *> configuration section (line 27). The class definition
      *> itself is legal 2002 source (the same class with the paragraph
      *> moved to the class definition's own configuration section
      *> compiles clean at --std 2002), so the one diagnosis is SR3.
      *> The six pairs of paragraph and definition are g2cfg01..06.
       IDENTIFICATION DIVISION.
       CLASS-ID. G2CFG06.
       IDENTIFICATION DIVISION.
       OBJECT.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
       END OBJECT.
       END CLASS G2CFG06.
