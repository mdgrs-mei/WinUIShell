using System.ComponentModel;
using Microsoft.UI.Xaml.Data;

namespace WinUIShell.Server;

#pragma warning disable CA1515 // Consider making public types internal
public sealed partial class DataSource : INotifyPropertyChanged, ICustomPropertyProvider
#pragma warning restore CA1515
{
    private sealed class Member
    {
        public string BindName = "";
        public object? Value;
    }

    // Make binding case-insensitive as variable names in PowerShell are case-insensitive.
    private readonly Dictionary<string, Member> _members = new(StringComparer.OrdinalIgnoreCase);

    public event PropertyChangedEventHandler? PropertyChanged;
    public Type Type { get => GetType(); }

    public object? GetMember(string memberName)
    {
        ArgumentNullException.ThrowIfNull(memberName);
        if (_members.TryGetValue(memberName, out Member? item))
        {
            return item.Value;
        }
        else
        {
            return null;
        }
    }

    public void SetMember(string memberName, object? value)
    {
        ArgumentNullException.ThrowIfNull(memberName);
        if (_members.TryGetValue(memberName, out Member? item))
        {
            item.Value = value;
        }
        else
        {
            item = new Member { BindName = memberName, Value = value };
            _members[memberName] = item;
        }
        PropertyChanged?.Invoke(this, new PropertyChangedEventArgs(item.BindName));
    }

    public ICustomProperty? GetCustomProperty(string name)
    {
        // This is called from the binding engine with a name that XAML requests (bind name).
        // Record the bind name so that we can always raise the PropertyChanged event with the name that XAML requires.

        ArgumentNullException.ThrowIfNull(name);
        if (_members.TryGetValue(name, out Member? item))
        {
            item.BindName = name;
            return new DataSourceCustomProperty(name, item.Value?.GetType() ?? typeof(object));
        }
        else
        {
            // Record the bind name so that we can bind it later when the value is set.
            item = new Member { BindName = name, Value = null };
            _members[name] = item;
            return new DataSourceCustomProperty(name, typeof(object));
        }
    }

    public ICustomProperty GetIndexedProperty(string name, Type type)
    {
        return null!;
    }

    public string GetStringRepresentation()
    {
        return ToString()!;
    }
}
