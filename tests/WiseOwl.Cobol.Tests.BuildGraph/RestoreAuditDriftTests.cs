// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.IO.Compression;
using System.Net;
using System.Net.Sockets;
using System.Text.Json;
using System.Text.RegularExpressions;
using System.Xml.Linq;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.BuildGraph;

/// <summary>⛔ A RESTORE FAILS FOR WHAT THE PACKAGE AUDIT FINDS, NEVER BECAUSE THE AUDIT CANNOT REACH ITS SOURCE.
/// <para>THE FAILURE IT GUARDS. NuGet audits the packages of every restore against the vulnerability data of its sources, and the
/// repository's <c>Directory.Build.props</c> makes every warning an error. NU1900 is the audit failing to reach a source, so while
/// nuget.org is unreachable every fresh restore (each CI job's, each staged build of this assembly) would end in error NU1900: a red
/// verdict on a tree with nothing wrong in it. So NU1900 alone is not an error, and what the audit finds (NU1901 to NU1904, a package
/// with a known vulnerability) is. And the staged builds of this assembly audit nothing (<see cref="StagedRepository"/>): the tree's
/// own restore audits its packages, and a staged copy has no reason to ask the network anything.</para>
/// <para>THE TEST stages the repository's build files, as committed, with a library that references one package, which it writes
/// into a package source of the staged repository's own. The staged <c>nuget.config</c> names two package sources and maps each
/// package to one, as the repository's does: that directory, which holds the package, and an address on this host that nothing
/// listens on, which every other package maps to and no restore of the library asks. The audit asks every source for vulnerability
/// data and cannot reach the address, as it cannot reach nuget.org in an outage: the restore needs no network, and the audit fails
/// without one, the same on every host.</para>
/// <list type="number">
/// <item>With the audit on, the library builds, the build says in warning NU1900 that the audit could not reach that address, and
/// NuGet's record of the restore makes every warning an error but NU1900 (none of NU1901 to NU1904 excepted, none silenced).</item>
/// <item>Built as this assembly builds every staged copy, the library's restore audits nothing.</item>
/// <item>The repository's <c>nuget.config</c> names no audit source (<c>auditSources</c>). An unreachable audit source raises NU1905
/// (it gave no vulnerability data) beside NU1900, and a reachable source that serves none raises it too, the tree's fault, so it
/// stays an error.</item>
/// </list>
/// <para>With NU1900 an error, as every other warning, the first is RED: the restore fails with error NU1900.</para></summary>
[Trait("Sweep", "tree")]
public sealed class RestoreAuditDriftTests
{
    /// <summary>What the staged build reads: the repository's build files, as committed. The library, its package and the
    /// <c>nuget.config</c> that names their sources are the test's own.</summary>
    private static readonly TreeScope Staged = new(
        Under: ["Directory.Build.", "Directory.Packages.props", "global.json"],
        Kinds: [".props", ".targets", ".json"]);

    private const string Library = "Audited";
    private const string Package = "WiseOwl.Staged.Audited";
    private const string PackageVersion = "1.0.0";

    /// <summary>The staged repository's own package source, a directory beside its <c>nuget.config</c>.</summary>
    private const string Source = "package-source";

    /// <summary>The codes of what the audit finds: a package with a known vulnerability, low (NU1901) to critical (NU1904).</summary>
    private static readonly string[] Findings = ["NU1901", "NU1902", "NU1903", "NU1904"];

    private const string LibraryProject = $"""
        <Project Sdk="Microsoft.NET.Sdk">
          <ItemGroup>
            <PackageVersion Include="{Package}" Version="{PackageVersion}" />
            <PackageReference Include="{Package}" />
          </ItemGroup>
        </Project>

        """;

    /// <summary>A line of a build log that reports NU1900, and whether as a warning or an error.</summary>
    private static readonly Regex Nu1900 = new(@"^.*\b(warning|error) NU1900:.*$", RegexOptions.Multiline | RegexOptions.Compiled);

    [Fact]
    public void ARestoreWhoseAuditCannotReachItsSource_Builds_AndSaysSoInAWarning()
    {
        string unreachable = $"https://127.0.0.1:{ClosedPort()}/v3/index.json";
        using var staged = StagedRepository.Stage("restore-audit-", TrackedTree.Files(Staged), atLeast: 4, new Dictionary<string, string>
        {
            ["nuget.config"] = NuGetConfig(unreachable),
            [$"{Library}/{Library}.csproj"] = LibraryProject,
        });
        WritePackage(staged.At(Source, $"{Package}.{PackageVersion}.nupkg"));
        string project = staged.At(Library, Library + ".csproj");
        string record = staged.At(Library, "obj", Library + ".csproj.nuget.dgspec.json");
        string packages = "-p:RestorePackagesPath=" + staged.At("packages");

        var (audited, log) = staged.Build(project, "a restore whose package audit cannot reach its source", "-p:NuGetAudit=true", packages);
        var reports = Reports(log);
        Assert.True(audited == 0, $"a restore whose package audit cannot reach its source fails the build (exit {audited}):\n"
            + string.Join("\n", reports.Select(r => r.Line)) + "\n" + StagedRepository.Tail(log));
        Assert.True(reports.Any(r => r.Kind == "warning" && r.Line.Contains(unreachable, StringComparison.Ordinal))
            && reports.All(r => r.Kind == "warning"),
            $"the build does not say, in warning NU1900 and in no error, that the audit could not reach {unreachable}, so the case did not "
            + "test what the audit's failure is:\n" + string.Join("\n", reports.Select(r => r.Line)) + "\n" + StagedRepository.Tail(log));
        var restore = RestoreRecord.Of(record);
        Assert.True(restore.Audit == "true" && restore.AllWarningsAsErrors && restore.NotAsErrors.Contains("NU1900")
            && !Findings.Any(f => restore.NotAsErrors.Contains(f) || restore.NoWarn.Contains(f)),
            $"NuGet's record of the audited restore ({record}) is not every warning an error but NU1900: audit {restore.Audit}, every "
            + $"warning an error {restore.AllWarningsAsErrors}, not as errors [{string.Join(", ", restore.NotAsErrors)}], silenced "
            + $"[{string.Join(", ", restore.NoWarn)}]; what the audit finds ({string.Join(", ", Findings)}) must stay an error");

        var (quiet, quietLog) = staged.Build(project, "a staged restore", packages);
        var unaudited = RestoreRecord.Of(record);
        Assert.True(quiet == 0 && unaudited.Audit == "false" && Reports(quietLog).Count == 0,
            $"a staged build's restore audits its packages (audit {unaudited.Audit}, exit {quiet}), so it asks the network for "
            + "vulnerability data:\n" + StagedRepository.Tail(quietLog));
    }

    /// <summary>The repository's <c>nuget.config</c> names no audit source, so the audit asks the package sources. NuGet raises NU1905
    /// (the source gave no vulnerability data) for an unreachable audit source beside NU1900, and NU1905 stays an error, so an audit
    /// source would fail every fresh restore while it was unreachable.</summary>
    [Fact]
    public void TheRepositorysNuGetConfig_NamesNoAuditSource()
    {
        var named = XDocument.Load(TestRepo.At("nuget.config")).Descendants().Where(e => e.Name.LocalName == "auditSources")
            .SelectMany(e => e.Elements().Where(s => s.Name.LocalName == "add"))
            .Select(s => $"{(string?)s.Attribute("key")}={(string?)s.Attribute("value")}").ToList();
        Assert.True(named.Count == 0,
            $"nuget.config names an audit source ({string.Join(", ", named)}): NuGet raises NU1905 for an unreachable audit source beside "
            + "NU1900, and NU1905 is an error, so an outage of that source fails every fresh restore (DESIGN-test-build-ci.md section 1.4)");
    }

    /// <summary>The judges, on a planted log and a planted record: a warning NU1900 from an error NU1900, and the record's audit and
    /// warning properties.</summary>
    [Fact]
    public void TheJudges_TellAWarningFromAnError_AndReadNuGetsRecord()
    {
        const string log = """
                 C:\x\Audited\Audited.csproj : warning NU1900: Error occurred while getting package vulnerability data: Unable to load the service index for source https://127.0.0.1:9/v3/index.json.
                 C:\x\Audited\Audited.csproj : error NU1900: Warning As Error: Error occurred while getting package vulnerability data: Unable to load the service index for source https://127.0.0.1:9/v3/index.json.
                 C:\x\Audited\Audited.csproj : warning NU1901: Package 'A' 1.0.0 has a known low severity vulnerability
            """;
        Assert.Equal(["warning", "error"], Reports(log).Select(r => r.Kind));
        const string record = """
            {"format": 1, "restore": {"C:\\x\\Audited\\Audited.csproj": {}}, "projects": {"C:\\x\\Audited\\Audited.csproj": {
              "version": "1.0.0", "restore": {"projectUniqueName": "C:\\x\\Audited\\Audited.csproj",
              "warningProperties": {"allWarningsAsErrors": true, "noWarn": ["NU1701"], "warnAsError": ["NU1605"], "warnNotAsError": ["NU1900"]},
              "restoreAuditProperties": {"enableAudit": "true", "auditLevel": "low", "auditMode": "all"}}}}}
            """;
        Assert.Equal(new RestoreRecord("true", true, ["NU1900"], ["NU1701"]), RestoreRecord.Parse(record), RestoreRecord.Same);
        Assert.Equal(new RestoreRecord("(none)", false, [], []), RestoreRecord.Parse("""{"projects": {"p": {"restore": {}}}}"""),
            RestoreRecord.Same);
    }

    private static List<(string Kind, string Line)> Reports(string log) =>
        [.. Nu1900.Matches(log).Select(m => (m.Groups[1].Value, m.Value.Trim())).Distinct()];

    /// <summary>A port of the loopback address that nothing listens on: one the system handed out, closed again.</summary>
    private static int ClosedPort()
    {
        var listener = new TcpListener(IPAddress.Loopback, 0);
        listener.Start();
        int port = ((IPEndPoint)listener.LocalEndpoint).Port;
        listener.Stop();
        return port;
    }

    /// <summary>The staged repository's sources: its own package directory, which the library's one package maps to, and a source
    /// nothing listens on, which every other package maps to. The list clears what a user's or the machine's configuration would
    /// add.</summary>
    private static string NuGetConfig(string unreachable) => $"""
        <?xml version="1.0" encoding="utf-8"?>
        <configuration>
          <packageSources>
            <clear />
            <add key="staged" value="{Source}" />
            <add key="unreachable" value="{unreachable}" />
          </packageSources>
          <packageSourceMapping>
            <packageSource key="staged">
              <package pattern="{Package}" />
            </packageSource>
            <packageSource key="unreachable">
              <package pattern="*" />
            </packageSource>
          </packageSourceMapping>
        </configuration>

        """;

    /// <summary>The package the library references, as a package directory holds it: a .nupkg whose one entry is its manifest.</summary>
    private static void WritePackage(string path)
    {
        Directory.CreateDirectory(Path.GetDirectoryName(path)!);
        using var archive = ZipFile.Open(path, ZipArchiveMode.Create);
        using var manifest = new StreamWriter(archive.CreateEntry(Package + ".nuspec").Open());
        manifest.Write($"""
            <?xml version="1.0" encoding="utf-8"?>
            <package xmlns="http://schemas.microsoft.com/packaging/2013/05/nuspec.xsd">
              <metadata>
                <id>{Package}</id>
                <version>{PackageVersion}</version>
                <authors>staged</authors>
                <description>The package a staged restore audits.</description>
              </metadata>
            </package>

            """);
    }

    /// <summary>NuGet's record of a project's restore (<c>obj/&lt;project&gt;.nuget.dgspec.json</c>): whether it audits, and which
    /// warnings are errors.</summary>
    private sealed record RestoreRecord(string Audit, bool AllWarningsAsErrors, IReadOnlyList<string> NotAsErrors,
        IReadOnlyList<string> NoWarn)
    {
        public static readonly IEqualityComparer<RestoreRecord> Same = EqualityComparer<RestoreRecord>.Create(
            (a, b) => a!.Audit == b!.Audit && a.AllWarningsAsErrors == b.AllWarningsAsErrors
                && a.NotAsErrors.SequenceEqual(b.NotAsErrors) && a.NoWarn.SequenceEqual(b.NoWarn));

        public static RestoreRecord Of(string path) => Parse(File.ReadAllText(path));

        public static RestoreRecord Parse(string json)
        {
            using var document = JsonDocument.Parse(json);
            JsonElement restore = document.RootElement.GetProperty("projects").EnumerateObject().Single().Value.GetProperty("restore");
            string audit = restore.TryGetProperty("restoreAuditProperties", out var auditing)
                && auditing.TryGetProperty("enableAudit", out var enabled) ? enabled.GetString() ?? "(none)" : "(none)";
            JsonElement warnings = restore.TryGetProperty("warningProperties", out var properties) ? properties : default;
            bool all = warnings.ValueKind == JsonValueKind.Object && warnings.TryGetProperty("allWarningsAsErrors", out var every)
                && every.GetBoolean();
            return new(audit, all, Codes(warnings, "warnNotAsError"), Codes(warnings, "noWarn"));
        }

        private static List<string> Codes(JsonElement warnings, string name) =>
            warnings.ValueKind == JsonValueKind.Object && warnings.TryGetProperty(name, out var codes)
                ? [.. codes.EnumerateArray().Select(c => c.GetString() ?? "")]
                : [];
    }
}
