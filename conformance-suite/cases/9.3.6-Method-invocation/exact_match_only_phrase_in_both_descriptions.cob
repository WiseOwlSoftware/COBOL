*>--- conformance-case
*> id: exact_match_only_phrase_in_both_descriptions
*> rules: [GR-9.3.6-L4.2, 2014-GR-9.3.6-L4.2]
*> accept: {from: 2014}
*> requires: [A.4.10]
*> source-format: free
*>---
*> §2023:9.3.6 and §2014:9.3.6, the criteria of an exact match, 2) c): for a parameter described with a class-name the
*> argument is described with the same one, "and the presence or absence of the FACTORY and ONLY phrases is the same in
*> both descriptions".
*> The classes P7D2OE and P7D2OG have a method of the same name. The first parameter is an elementary item in P7D2OE and a
*> group item in P7D2OG, the second is described alike in both. P7D2OEG inherits P7D2OE then P7D2OG. The first argument GR,
*> passed by content, is an exact match of the group item: when the second argument is an exact match too, the method of
*> P7D2OG is an exact match and is bound; when it only matches, no method is an exact match and the first class of the
*> INHERITS clause, P7D2OE, is bound.
*> The second parameter is OBJECT REFERENCE P7D2OK ONLY. KO is described so too: G. NULL can be set to it and is
*> described with no class-name: E.
*> A compiler that takes no argument with the ONLY phrase as an exact match prints E in both lines; one that takes each
*> argument that matches as an exact match prints G in both.
IDENTIFICATION DIVISION.
CLASS-ID. P7D2OK INHERITS FROM BASE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS BASE.
END CLASS P7D2OK.
IDENTIFICATION DIVISION.
CLASS-ID. P7D2OE INHERITS FROM BASE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS BASE
    CLASS P7D2OK.
IDENTIFICATION DIVISION.
OBJECT.
PROCEDURE DIVISION.
METHOD-ID. MKO.
DATA DIVISION.
LINKAGE SECTION.
01 P PIC X(4).
01 Q USAGE OBJECT REFERENCE P7D2OK ONLY.
PROCEDURE DIVISION USING P Q.
    DISPLAY "MKO E".
END METHOD MKO.
END OBJECT.
END CLASS P7D2OE.
IDENTIFICATION DIVISION.
CLASS-ID. P7D2OG INHERITS FROM BASE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS BASE
    CLASS P7D2OK.
IDENTIFICATION DIVISION.
OBJECT.
PROCEDURE DIVISION.
METHOD-ID. MKO.
DATA DIVISION.
LINKAGE SECTION.
01 P.
   05 PT PIC X(4).
01 Q USAGE OBJECT REFERENCE P7D2OK ONLY.
PROCEDURE DIVISION USING P Q.
    DISPLAY "MKO G".
END METHOD MKO.
END OBJECT.
END CLASS P7D2OG.
IDENTIFICATION DIVISION.
CLASS-ID. P7D2OEG INHERITS FROM P7D2OE P7D2OG.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS P7D2OE
    CLASS P7D2OG.
END CLASS P7D2OEG.
IDENTIFICATION DIVISION.
PROGRAM-ID. P7D2OP.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS P7D2OK
    CLASS P7D2OEG.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 GR.
   05 GR1 PIC X(4) VALUE "GRUP".
01 O USAGE OBJECT REFERENCE P7D2OEG.
01 KO USAGE OBJECT REFERENCE P7D2OK ONLY.
PROCEDURE DIVISION.
MAIN-PARA.
    INVOKE P7D2OEG "NEW" RETURNING O
    INVOKE P7D2OK "NEW" RETURNING KO
    INVOKE O "MKO" USING BY CONTENT GR BY CONTENT KO
    INVOKE O "MKO" USING BY CONTENT GR BY CONTENT NULL
    STOP RUN.
END PROGRAM P7D2OP.
