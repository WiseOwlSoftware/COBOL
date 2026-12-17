// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Lowering.Tree;
using WiseOwl.Cobol.Compiler.Binding.Model;
using static WiseOwl.Cobol.Lowering.Tree.EmitFamily;

namespace WiseOwl.Cobol.Tests.Unit.Backend.Cil.Families;

/// <summary>
/// THE FRONTIER WITNESSES OF THE IL PRINTER (kb/Work PB6834 P6, PB6939): one program per construct the bound-tree CIL lowering refused, kept as the IL printer's
/// frontier. Each states the families its tree holds that are not Converted yet (<see cref="CilWitnessProgram.Pending"/>). While one of them is below Converted the IL
/// printer refuses the program and writes nothing; once none is, the program compiles under both IL writers and runs as the C# image of the same tree runs
/// (<c>CilRefusalTests</c> holds both). Each program is a valid COBOL program the C# back end compiles, so a refusal is the back end's, never the source's.
/// </summary>
internal static class CilRefusalWitnesses
{
    /// <summary>A program named <paramref name="id"/> with the WORKING-STORAGE entries <paramref name="data"/> and the
    /// procedure <paramref name="procedure"/>, after <paramref name="environment"/> (the ENVIRONMENT DIVISION, or empty).</summary>
    private static string Program(string id, string data, string procedure, string environment = "") => CilWitnesses.Fixed($"""
        IDENTIFICATION DIVISION.
        PROGRAM-ID. {id}.
        {environment}
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 N PIC 9(3) VALUE 1.
        {data}
        PROCEDURE DIVISION.
        MAIN-PARA.
        {procedure}
            STOP RUN.
        """);

    private static CilWitnessProgram R(string name, int edition, string source, string rule, params EmitFamily[] pending) =>
        new(name, edition, source, rule) { Pending = pending };


    /// <summary>A program the external repository publishes, for a witness that names it.</summary>
    private static readonly string PublishedProgram = CilWitnesses.Fixed("""
        IDENTIFICATION DIVISION.
        PROGRAM-ID. PUBPROG.
        PROCEDURE DIVISION.
        MAIN-PARA.
            GOBACK.
        """);

    /// <summary>A class the external repository publishes, for a witness that names it.</summary>
    private static readonly string PublishedClass = CilWitnesses.Fixed("""
        IDENTIFICATION DIVISION.
        CLASS-ID. PUBCLASS.
        END CLASS PUBCLASS.
        """);

    /// <summary>Every frontier witness.</summary>
    public static IReadOnlyList<CilWitnessProgram> All { get; } =
    [
        // ── Statements ──
        R("rdispnumlit", 2023, Program("RDISPNUMLIT", "", "    DISPLAY 5."), "DISPLAY of a numeric literal"),
        R("rmoverecv", 2023, Program("RMOVERECV", "01 X PIC X.", "    MOVE 1 TO X."), "MOVE to an alphanumeric item"),
        R("rmovezero", 2023, Program("RMOVEZERO", "", "    MOVE ZERO TO N."), "MOVE of a figurative constant"),
        R("rmoveall", 2023, Program("RMOVEALL", "", "    MOVE ALL \"1\" TO N."), "MOVE ALL literal"),
        R("rmovegroup", 2023, Program("RMOVEGROUP", "01 G.\n    05 X PIC X.\n01 M PIC 9(3) VALUE 1.", "    MOVE G TO M."), "MOVE of a group to a numeric item"),
        R("rmovesend", 2023, Program("RMOVESEND", "", "    MOVE 1.5 TO N."), "MOVE of a literal with a fraction"),
        R("rmovesendval", 2023, Program("RMOVESENDVAL", "01 A PIC 9(3) VALUE 5.\n01 B PIC 9(3) VALUE 1.\n01 C PIC 9(3) VALUE 1.",
            "    MOVE A TO B C."), "MOVE of an item to several receivers (the binder stores the sender once, before the moves)"),
        R("raddsize", 2023, Program("RADDSIZE", "", "    ADD 1 TO N ON SIZE ERROR DISPLAY \"E\" END-ADD."), "ADD ON SIZE ERROR"),
        R("radd85", 85, Program("RADD85", "", "    ADD 1 TO N."), "ADD under COBOL-85"),
        R("raddfrac", 2023, Program("RADDFRAC", "", "    ADD 1.5 TO N."), "ADD of a literal with a fraction"),
        R("raddwideop", 2023, Program("RADDWIDEOP", "01 W PIC 9(20) VALUE 1.", "    ADD W TO N."), "ADD of a 20-digit operand"),
        R("raddwiderecv", 2023, Program("RADDWIDERECV", "01 W PIC 9(20) VALUE 1.", "    ADD 1 TO W."), "ADD to a 20-digit receiver"),
        R("rstopstatus", 2023, Program("RSTOPSTATUS", "", "    STOP RUN WITH NORMAL STATUS."), "STOP RUN WITH NORMAL STATUS"),
        R("rgobackstatus", 2023, Program("RGOBACKSTATUS", "", "    GOBACK WITH NORMAL STATUS."), "GOBACK WITH NORMAL STATUS"),

        // ── Statement families ──
        R("raccept", 2023, Program("RACCEPT", "", "    ACCEPT N."), "ACCEPT"),
        R("rsubtract", 2023, Program("RSUBTRACT", "", "    SUBTRACT 1 FROM N."), "SUBTRACT"),
        R("rexitprogram", 2023, Program("REXITPROGRAM", "", "    EXIT PROGRAM."), "EXIT PROGRAM"),
        R("rif", 2023, Program("RIF", "", "    IF N = 1 DISPLAY \"x\" END-IF."), "IF (its condition reads N through the place text until place access converts)"),
        R("rperform", 2023, Program("RPERFORM", "", "    PERFORM 2 TIMES\n        DISPLAY \"x\"\n    END-PERFORM."), "an inline PERFORM"),
        R("ralter", 85, CilWitnesses.Fixed("""
            IDENTIFICATION DIVISION.
            PROGRAM-ID. RALTER.
            PROCEDURE DIVISION.
            MAIN-PARA.
                ALTER P1 TO PROCEED TO P3.
                GO TO P1.
            P1.
                GO TO P2.
            P2.
                STOP RUN.
            P3.
                STOP RUN.
            """), "ALTER and the GO TO it alters"),
        R("rinitialize", 2023, Program("RINITIALIZE", "", "    INITIALIZE N."), "INITIALIZE"),
        R("rcall", 2023, Program("RCALL", "", "    CALL \"SUBPROG\"."), "CALL"),
        // §2023:14.2.3 GR8 and GR9, §2023:14.9.4.4 GR4: the callee shows ABC 42 X7, the caller then ZZZ 42 X7 123. A BY REFERENCE argument's area is the place access
        // family's positions (CallEmitter.AreaNode), recorded as text until that family converts.
        R("rcallusing", 2023, CilWitnesses.Fixed("""
            IDENTIFICATION DIVISION.
            PROGRAM-ID. CALLFORMALS.
            DATA DIVISION.
            WORKING-STORAGE SECTION.
            01 A PIC X(3) VALUE "ABC".
            01 N PIC 9(2) VALUE 42.
            01 G.
               05 G1 PIC X VALUE "X".
               05 G2 PIC 9 VALUE 7.
            01 RV PIC 9(3) VALUE 0.
            PROCEDURE DIVISION.
            MAIN-P.
                CALL "SUBF" USING BY REFERENCE A
                    BY CONTENT N BY CONTENT G
                    RETURNING RV.
                DISPLAY A " " N " " G1 G2 " " RV.
                STOP RUN.
            IDENTIFICATION DIVISION.
            PROGRAM-ID. SUBF.
            DATA DIVISION.
            LINKAGE SECTION.
            01 P PIC X(3).
            01 Q PIC 9(2).
            01 H.
               05 H1 PIC X.
               05 H2 PIC 9.
            01 R PIC 9(3).
            PROCEDURE DIVISION USING P Q H RETURNING R.
            SUB-P.
                DISPLAY P " " Q " " H1 H2.
                MOVE "ZZZ" TO P.
                MOVE 9 TO Q.
                MOVE "Y" TO H1.
                MOVE 123 TO R.
                GOBACK.
            END PROGRAM SUBF.
            END PROGRAM CALLFORMALS.
        
            """), "CALL USING BY REFERENCE and BY CONTENT, and the activated program's formals and RETURNING item", InterProgramCommunication, StringHandling, Display, Unconverted),
        R("rset", 2023, Program("RSET", "", "    SET SW1 TO ON.",
            "ENVIRONMENT DIVISION.\nCONFIGURATION SECTION.\nSPECIAL-NAMES.\n    SWITCH-1 IS SW1 ON STATUS IS SW1-ON."),
            "SET of a switch"),
        R("rinspect", 2023, Program("RINSPECT", "01 K PIC 9(3) VALUE 0.", "    INSPECT N TALLYING K FOR ALL \"1\"."), "INSPECT TALLYING into a counter (the counter is read and stored through the place text until place access converts)"),
        R("rpointer", 2023, Program("RPOINTER", "01 P USAGE POINTER.", "    SET P TO NULL."), "SET of a pointer"),
        R("rraise", 2023, Program("RRAISE", "", "    RAISE EXCEPTION EC-SIZE-OVERFLOW."), "RAISE (its exception machinery is a tree)"),
        R("rlocale", 2023, Program("RLOCALE", "", "    SET LOCALE LC_ALL TO USER-DEFAULT."), "SET LOCALE"),
        R("rinvoke", 2023, Program("RINVOKE", "01 O USAGE OBJECT REFERENCE.", "    INVOKE O \"Run\"."), "INVOKE", ObjectOrientedStatements),
        R("rcommit", 2023, Program("RCOMMIT", "", "    COMMIT."), "COMMIT, whose foreign-file check (the USE hook of a file this element does not describe) is emit-tree nodes"),
        R("rmovecorr", 2023, Program("RMOVECORR", "01 G1.\n    05 A PIC 9.\n01 G2.\n    05 A PIC 9.", "    MOVE CORRESPONDING G1 TO G2."),
            "MOVE CORRESPONDING"),
        // ── Data ──
        R("rgroup", 2023, Program("RGROUP", "01 G.\n    05 A PIC 9.", ""), "a group item"),
        R("ralnum", 2023, Program("RALNUM", "01 X PIC X(3).", ""), "an alphanumeric item"),
        R("rfraction", 2023, Program("RFRACTION", "01 F PIC 9V9.", ""), "a fraction"),
        R("rredefines", 2023, Program("RREDEFINES", "01 A PIC 9.\n01 B REDEFINES A PIC 9.", ""), "REDEFINES"),
        R("rlevel88", 2023, Program("RLEVEL88", "01 A PIC 9.\n    88 A-ON VALUE 1.", ""), "a condition-name"),
        R("rglobal", 2023, Program("RGLOBAL", "01 A PIC 9 GLOBAL.", ""), "GLOBAL"),
        R("rsameas", 2023, Program("RSAMEAS", "01 B SAME AS N.", ""), "SAME AS"),
        R("rsync", 2023, Program("RSYNC", "01 A PIC 9 SYNCHRONIZED.", ""), "SYNCHRONIZED"),
        R("rvaluezero", 2023, Program("RVALUEZERO", "01 A PIC 9 VALUE ZERO.", ""), "VALUE ZERO"),

        // ── The compilation and the unit ──
        R("rturn", 2023, CilWitnesses.Fixed(">>TURN EC-ALL CHECKING ON") + Program("RTURN", "", ""), "TURN checking on"),
        R("rfiles", 2023, CilWitnesses.Fixed("""
            IDENTIFICATION DIVISION.
            PROGRAM-ID. RFILES.
            ENVIRONMENT DIVISION.
            INPUT-OUTPUT SECTION.
            FILE-CONTROL.
                SELECT F ASSIGN TO "f.dat".
            DATA DIVISION.
            FILE SECTION.
            FD F.
            01 FR PIC X(10).
            PROCEDURE DIVISION.
            MAIN-PARA.
                STOP RUN.
            """), "a file"),
        R("rfunction", 2023, CilWitnesses.Fixed("""
            IDENTIFICATION DIVISION.
            FUNCTION-ID. RFUNCTION.
            DATA DIVISION.
            LINKAGE SECTION.
            01 R PIC 9.
            PROCEDURE DIVISION RETURNING R.
            MAIN-PARA.
                MOVE 1 TO R.
                GOBACK.
            END FUNCTION RFUNCTION.
            IDENTIFICATION DIVISION.
            PROGRAM-ID. RFUNCMAIN.
            ENVIRONMENT DIVISION.
            CONFIGURATION SECTION.
            REPOSITORY.
                FUNCTION RFUNCTION.
            PROCEDURE DIVISION.
            MAIN-PARA.
                DISPLAY FUNCTION RFUNCTION.
                STOP RUN.
            END PROGRAM RFUNCMAIN.
            """), "a FUNCTION-ID and its activation"),
        R("rnested", 2023, CilWitnesses.Fixed("""
            IDENTIFICATION DIVISION.
            PROGRAM-ID. RNESTED.
            PROCEDURE DIVISION.
            MAIN-PARA.
                STOP RUN.
            IDENTIFICATION DIVISION.
            PROGRAM-ID. INNER.
            PROCEDURE DIVISION.
            INNER-PARA.
                GOBACK.
            END PROGRAM INNER.
            END PROGRAM RNESTED.
            """), "a contained program"),
        R("rinitial", 2023, CilWitnesses.Fixed("""
            IDENTIFICATION DIVISION.
            PROGRAM-ID. RINITIAL IS INITIAL.
            PROCEDURE DIVISION.
            MAIN-PARA.
                STOP RUN.
            """), "an INITIAL program"),
        R("rtwo", 2023, CilWitnesses.Fixed("""
            IDENTIFICATION DIVISION.
            PROGRAM-ID. RTWO.
            PROCEDURE DIVISION.
            MAIN-PARA.
                STOP RUN.
            END PROGRAM RTWO.
            IDENTIFICATION DIVISION.
            PROGRAM-ID. RTWOB.
            PROCEDURE DIVISION.
            MAIN-PARA.
                GOBACK.
            END PROGRAM RTWOB.
            """), "two programs"),
        R("rlinkage", 2023, CilWitnesses.Fixed("""
            IDENTIFICATION DIVISION.
            PROGRAM-ID. RLINKAGE.
            DATA DIVISION.
            LINKAGE SECTION.
            01 P PIC 9.
            PROCEDURE DIVISION USING P.
            MAIN-PARA.
                GOBACK.
            """), "a parameter"),
        // a group formal: the host entry class publishes its record struct (the Repository family, DESIGN-external-repository §6.2), which the IL printer takes, and the
        // formal's adaptation and pointer cells are nodes; its copy-in into the group's storage is the place renderer's text still (InterProgramDoors.TextStatement)
        R("rpubgroup", 2023, CilWitnesses.Fixed("""
            IDENTIFICATION DIVISION.
            PROGRAM-ID. RPUBGROUP.
            DATA DIVISION.
            LINKAGE SECTION.
            01 G.
               05 A PIC 9.
               05 B PIC X(2).
            PROCEDURE DIVISION USING G.
            MAIN-PARA.
                GOBACK.
            """), "a group parameter, whose record the host entry publishes", Unconverted),
        R("rlocal", 2023, CilWitnesses.Fixed("""
            IDENTIFICATION DIVISION.
            PROGRAM-ID. RLOCAL.
            DATA DIVISION.
            LOCAL-STORAGE SECTION.
            01 L PIC 9.
            PROCEDURE DIVISION.
            MAIN-PARA.
                STOP RUN.
            """), "LOCAL-STORAGE"),
        R("rtypedef", 2023, Program("RTYPEDEF", "01 T TYPEDEF PIC 9.", ""), "a TYPEDEF"),
        R("rexternal", 2023, Program("REXTERNAL", "01 A PIC 9 EXTERNAL.", ""), "an EXTERNAL item's backing"),
        R("rreport", 2023, CilWitnesses.Fixed("""
            IDENTIFICATION DIVISION.
            PROGRAM-ID. RREPORT.
            ENVIRONMENT DIVISION.
            INPUT-OUTPUT SECTION.
            FILE-CONTROL.
                SELECT F ASSIGN TO "r.txt".
            DATA DIVISION.
            FILE SECTION.
            FD F REPORT IS RPT.
            REPORT SECTION.
            RD RPT PAGE LIMIT 66.
            01 TYPE DETAIL LINE 1.
                05 COLUMN 1 PIC X(2) VALUE "HI".
            PROCEDURE DIVISION.
            MAIN-PARA.
                STOP RUN.
            """), "a REPORT SECTION, whose file the compilation's admission refuses first; the unit's facts are still read", ReportScreenCommunicationSections, Unconverted),
        R("rcommunication", 85, CilWitnesses.Fixed("""
            IDENTIFICATION DIVISION.
            PROGRAM-ID. RCOMMUNICATION.
            DATA DIVISION.
            COMMUNICATION SECTION.
            CD CI FOR INPUT.
            01 CREC PIC X(87).
            PROCEDURE DIVISION.
            MAIN-PARA.
                STOP RUN.
            """), "a COMMUNICATION SECTION"),
        R("rdebug", 85, CilWitnesses.Fixed("""
            IDENTIFICATION DIVISION.
            PROGRAM-ID. RDEBUG.
            ENVIRONMENT DIVISION.
            CONFIGURATION SECTION.
            SOURCE-COMPUTER. X WITH DEBUGGING MODE.
            PROCEDURE DIVISION.
            DECLARATIVES.
            D SECTION.
                USE FOR DEBUGGING ON MAIN-PARA.
            END DECLARATIVES.
            S SECTION.
            MAIN-PARA.
                STOP RUN.
            """), "USE FOR DEBUGGING"),
        R("rsegment", 85, CilWitnesses.Fixed("""
            IDENTIFICATION DIVISION.
            PROGRAM-ID. RSEGMENT.
            PROCEDURE DIVISION.
            S1 SECTION 60.
            MAIN-PARA.
                STOP RUN.
            """), "an independent segment"),
        R("roptions", 2023, CilWitnesses.Fixed("""
            IDENTIFICATION DIVISION.
            PROGRAM-ID. ROPTIONS.
            OPTIONS.
                ARITHMETIC IS STANDARD-DECIMAL.
            PROCEDURE DIVISION.
            MAIN-PARA.
                STOP RUN.
            """), "an OPTIONS paragraph"),
        R("rcollating", 2023, CilWitnesses.Fixed("""
            IDENTIFICATION DIVISION.
            PROGRAM-ID. RCOLLATING.
            ENVIRONMENT DIVISION.
            CONFIGURATION SECTION.
            OBJECT-COMPUTER. X PROGRAM COLLATING SEQUENCE IS ALPHA.
            SPECIAL-NAMES.
                ALPHABET ALPHA IS EBCDIC.
            PROCEDURE DIVISION.
            MAIN-PARA.
                STOP RUN.
            """), "a PROGRAM COLLATING SEQUENCE"),
        R("rclass", 2023, CilWitnesses.Fixed("""
            IDENTIFICATION DIVISION.
            CLASS-ID. RCLASS.
            END CLASS RCLASS.
            """), "a CLASS-ID", ObjectOrientedUnits),
        R("rprogspec", 2023, CilWitnesses.Fixed("""
            IDENTIFICATION DIVISION.
            PROGRAM-ID. RPROGSPEC.
            ENVIRONMENT DIVISION.
            CONFIGURATION SECTION.
            REPOSITORY.
                PROGRAM PUBPROG.
            PROCEDURE DIVISION.
            MAIN-PARA.
                STOP RUN.
            """), "a program specifier naming a program of the external repository") with { Repository = PublishedProgram },
        R("rrepoclass", 2023, CilWitnesses.Fixed("""
            IDENTIFICATION DIVISION.
            PROGRAM-ID. RREPOCLASS.
            ENVIRONMENT DIVISION.
            CONFIGURATION SECTION.
            REPOSITORY.
                CLASS PUBCLASS.
            DATA DIVISION.
            WORKING-STORAGE SECTION.
            01 O USAGE OBJECT REFERENCE PUBCLASS.
            PROCEDURE DIVISION.
            MAIN-PARA.
                STOP RUN.
            """), "a class of the external repository", ObjectOrientedUnits) with { Repository = PublishedClass },
        R("rdigits", 2023, Program("RDIGITS", "", ""), "--numeric-display digits") with { NumericDisplay = NumericDisplayForm.Digits },
    ];
}
