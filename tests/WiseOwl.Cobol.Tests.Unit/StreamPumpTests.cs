using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>kb/Work PB6706: <see cref="StreamPump"/> runs its read loop off the thread pool and reports what the loop threw.
/// The starvation witness and the drift rule read the tracked tree and live in RepoDrift (<c>StreamPumpDriftTests</c>).</summary>
public sealed class StreamPumpTests
{
    [Fact]
    public async Task APumpFaultsWithWhatItsLoopThrew_AndReadsOffThePool()
    {
        bool? onPool = null;
        await StreamPump.Run(() => onPool = Thread.CurrentThread.IsThreadPoolThread, "probe");
        Assert.False(onPool);
        var fault = await Assert.ThrowsAsync<IOException>(() => StreamPump.Run(() => throw new IOException("planted"), "probe"));
        Assert.Equal("planted", fault.Message);
    }
}
