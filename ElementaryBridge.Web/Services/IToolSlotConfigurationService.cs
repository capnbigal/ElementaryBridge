using ElementaryBridge.Web.Models;

namespace ElementaryBridge.Web.Services;

public interface IToolSlotConfigurationService
{
    Task<IReadOnlyList<ToolSlotConfiguration>> GetAllAsync(CancellationToken cancellationToken = default);

    Task UpdateAsync(ToolSlotConfiguration item, CancellationToken cancellationToken = default);

    Task AddAsync(ToolSlotConfiguration item, CancellationToken cancellationToken = default);
}
