// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;

namespace WiseOwl.Cobol.Compiler.Binding.Procedure;

/// <summary>A PROCEDURE DIVISION section (ISO §2023:14.4.3): its contiguous paragraph pc range (paragraphs flatten
/// into the one pc sequence in source order, so a section is the <see cref="PcRange"/> [StartPc, EndPc]) and its
/// own paragraph map for qualified procedure-name resolution (ISO §2023:8.4.2.2: <c>para OF section</c>, and the
/// same-section implicit resolution of duplicated paragraph names).
/// <para>A section with zero paragraphs is legal (ISO §2023:14.4.2, "a section header followed by zero, one, or more
/// successive paragraphs"), and its range is <see cref="PcRange.IsEmpty"/>: there is no first statement to
/// transfer to. That is a carried bit, never <c>EndPc &lt; StartPc</c> arithmetic: a legal inverted THRU range
/// produces the same numbers (see <see cref="PcRange"/>).</para></summary>
/// <param name="name">The section-name as written.</param>
/// <param name="startPc">The pc of the section's first paragraph.</param>
/// <param name="headerLine">The 1-based line of the section header in the file that holds it.</param>
/// <param name="headerPlace">That line as a message names it (<see cref="EditionContext.LineWords"/>).</param>
/// <param name="isDeclarative">True for a section of the DECLARATIVES portion (ISO §2023:14.3). It is a property of
/// the section, not of its pc numbers: the declarative sections share the one pc space with the ordinary
/// procedure division (they are entered by the USE dispatch or an explicit PERFORM, ISO §2023:14.9.49.3 SR4), so "is this pc
/// below <c>EntryPc</c>" is an arithmetic re-derivation of a fact the collection already knows. The rules that
/// ask, §2023:14.9.28.3 SR11's PERFORM range, and §2023:14.9.49.3 SR3/SR4's declaratives boundary on every procedure-name
/// reference (<c>ProcedureReferenceRules.CheckDeclarativesBoundary</c>), ask about the SECTION.</param>
/// <param name="segment">The section's segment-number (<see cref="Segmentation.ValueOf"/>): the written one, else 0
/// (§1985:XVI.3.2.3 SR2).</param>
internal sealed class SectionInfo(string name, int startPc, int headerLine, string headerPlace, bool isDeclarative = false, int segment = 0)
{
    public string Name { get; } = name;

    /// <summary>The source line of the section header (DEBUG-LINE).
    /// Not its first paragraph's line: a section of no paragraphs has none.</summary>
    public int HeaderLine { get; } = headerLine;

    /// <summary>The line of the section header in the words of a diagnostic that names this declaration.</summary>
    public string HeaderPlace { get; } = headerPlace;

    /// <summary>The section's segment-number (§1985:XVI.3.2.4 GR1: "All sections which have the same segment-number constitute a
    /// program segment"); 0 when none is written (<see cref="Segmentation"/>).</summary>
    public int Segment { get; } = segment;

    /// <summary>Is this a section of the declaratives portion of the procedure division (ISO §2023:14.3)?</summary>
    public bool IsDeclarative { get; } = isDeclarative;

    /// <summary>Is this a compiled debugging section: "a section that contains a USE FOR DEBUGGING statement" (§1985:III.2),
    /// with WITH DEBUGGING MODE in force, so that its procedures exist? The rules that ask (§1985:XV.3.2.3 SR3 and SR5 on
    /// a reference to one of its procedures, SR11 on DEBUG-ITEM, general rule 1 on the statements in it) ask about the
    /// SECTION, so the fact is recorded where it is known, as <see cref="IsDeclarative"/> is.</summary>
    public bool IsDebugging { get; private set; }

    /// <summary>Record that the section's USE statement is a compiled USE FOR DEBUGGING (the one writer,
    /// <c>ProcedureTableBuilder.DeclCollectSection</c>).</summary>
    public void MarkDebugging() => IsDebugging = true;

    /// <summary>Is this the section of a USE BEFORE REPORTING statement? COBOL-85 states the rules on a reference to or from its
    /// procedures in the Report Writer module (§1985:XIII.4.9.4 GR2 and GR3), not in the modules of the file statements.</summary>
    public bool IsBeforeReporting { get; private set; }

    /// <summary>Record that the section's USE statement is a USE BEFORE REPORTING (the one writer,
    /// <c>ProcedureTableBuilder.DeclCollectSection</c>).</summary>
    public void MarkBeforeReporting() => IsBeforeReporting = true;

    /// <summary>The section's pc range: empty until <see cref="CloseAt"/> records a collected paragraph, and
    /// permanently empty for a zero-paragraph section.</summary>
    public PcRange Range { get; private set; } = PcRange.EmptyAt(startPc);

    /// <summary>The pc of §2023:14.9.14.4 GR7's "unnamed empty paragraph immediately following the last paragraph of the current
    /// section", where an EXIT SECTION of this section transfers control; null when the section has no such statement, and so
    /// no use for the paragraph. It is the last pc of <see cref="Range"/>, because the return mechanisms of the section come after it
    /// (its PERFORM, a SORT, MERGE or USE procedure that ends with it), and it is no part of the range of the section's last
    /// named paragraph, whose own return mechanism comes before it.</summary>
    public int? EndParagraphPc { get; private set; }

    /// <summary>Record that <paramref name="pc"/>, the last pc of the section, is its <see cref="EndParagraphPc"/> (the one writer,
    /// <c>ProcedureTableBuilder.CollectSectionBody</c>).</summary>
    public void EndWithUnnamedParagraph(int pc) => EndParagraphPc = pc;

    public int StartPc => Range.Start;
    public int EndPc => Range.End;
    /// <summary>Close the section at the last pc its paragraph collection reached. A section that collected
    /// nothing passes <c>StartPc − 1</c> and stays empty (§2023:14.4.2): the one place the zero-paragraph case is
    /// decided, so no consumer has to recognize it from the numbers.</summary>
    public void CloseAt(int lastPc)
    {
        if (lastPc >= Range.Start) Range = PcRange.Of(Range.Start, lastPc);
    }
}
