namespace ElementaryBridge.Web.Models;

public class ToolSlotConfigurationAudit
{
    public long AuditId { get; set; }
    public int ToolSlotConfigurationId { get; set; }
    public string AuditAction { get; set; } = string.Empty;
    public string FieldName { get; set; } = string.Empty;
    public string? OldValue { get; set; }
    public string? NewValue { get; set; }
    public DateTime ChangedOnUtc { get; set; }
    public string ChangedBy { get; set; } = string.Empty;
}
