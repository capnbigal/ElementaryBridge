using ElementaryBridge.Web.Models;

namespace ElementaryBridge.Web.Services;

public interface IToolSlotConfigurationAuditService
{
    Task<IReadOnlyList<ToolSlotConfigurationAudit>> GetAllAsync(CancellationToken cancellationToken = default);
}
