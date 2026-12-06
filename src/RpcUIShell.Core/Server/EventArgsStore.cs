namespace RpcUIShell.Core;

public class EventArgsStore : Singleton<EventArgsStore>
{
    private sealed class Entry
    {
        public ObjectId Id { get; set; } = ObjectId.Null;
        public int ReferenceCount { get; set; } = 1;
    }

    private readonly Dictionary<object, Entry> _entries = new(ReferenceEqualityComparer.Instance);

    public ObjectId Register(
        CommandQueueId queueId,
        string typeName,
        object eventArgs)
    {
        lock (_entries)
        {
            if (_entries.TryGetValue(eventArgs, out Entry? entry))
            {
                entry.ReferenceCount++;
                return entry.Id;
            }

            ObjectId id = CommandClient.Get().CreateObjectWithId(
                queueId,
                typeName,
                eventArgs);

            _entries.Add(eventArgs, new Entry { Id = id });

            return id;
        }
    }

    public void Remove(
        CommandQueueId queueId,
        object eventArgs)
    {
        lock (_entries)
        {
            if (_entries.TryGetValue(eventArgs, out Entry? entry))
            {
                entry.ReferenceCount--;
                if (entry.ReferenceCount > 0)
                    return;

                CommandClient.Get().RemoveObject(queueId, entry.Id);
                _ = _entries.Remove(eventArgs);
            }
        }
    }

}
