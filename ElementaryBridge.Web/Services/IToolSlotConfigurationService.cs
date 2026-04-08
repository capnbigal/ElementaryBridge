using ElementaryBridge.Web.Models;

namespace ElementaryBridge.Web.Services;

public interface IToolSlotConfigurationService
{
    Task<IReadOnlyList<ToolSlotConfiguration>> GetAllAsync(CancellationToken cancellationToken = default);
}
