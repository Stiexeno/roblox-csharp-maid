/// <summary>
/// Tracks cleanup tasks (Instances, RBXScriptConnections, callbacks, threads,
/// nested Maids, disposable tables) and disposes them in one call. The C# stub
/// gives IntelliSense; the runtime implementation lives in runtime/Maid.luau.
/// </summary>
public class Maid
{
    public Maid() { }

    /// <summary>
    /// Adds a task to be cleaned up later. Accepts an Instance (destroyed),
    /// RBXScriptConnection (disconnected), function/Action (invoked), thread
    /// (cancelled), or a table exposing DoCleaning, Destroy, or Disconnect —
    /// which covers nested Maids. Throws immediately on nil or unsupported types.
    /// </summary>
    public void GiveTask(object task) { }

    /// <summary>
    /// Keyed task slot. Assigning replaces the slot and cleans the old task;
    /// assigning null cleans the task and clears the slot. Same supported
    /// types as <see cref="GiveTask"/>.
    /// </summary>
    public object this[string key] { get => null; set { } }

    /// <summary>
    /// Snapshots the task list, clears it, then runs each task in insertion
    /// order. Each task is error-isolated (a throwing task warns and the rest
    /// still run). Re-entrant: tasks scheduled during cleanup don't fire in
    /// this pass.
    /// </summary>
    public void DoCleaning() { }

    /// <summary>
    /// Alias for <see cref="DoCleaning"/>. Lets a Maid be added as a task to a
    /// parent Maid.
    /// </summary>
    public void Destroy() { }
}
