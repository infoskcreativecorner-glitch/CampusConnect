using System.Text;
using CampusConnect.API.Authorization;
using CampusConnect.API.DTOs.Pipeline;
using CampusConnect.API.Interfaces;
using CampusConnect.API.Models;
using CampusConnect.API.Services;
using Microsoft.AspNetCore.Http;
using Microsoft.Extensions.Hosting;
using Microsoft.Extensions.Options;
using Moq;
using Xunit;

namespace CampusConnect.Tests;

public sealed class PipelineAndSecurityTests
{
    [Fact]
    public async Task GetApplicationDetail_OtherStudent_ThrowsForbidden()
    {
        var repo = new Mock<IPipelineSpRepository>();
        var elig = new Mock<IEligibilityService>();
        var logger = new Mock<IAppLogger>();

        repo.Setup(r => r.GetApplicationDetailAsync(100, It.IsAny<CancellationToken>()))
            .ReturnsAsync(new ApplicationDetailDto
            {
                Application = new ApplicationDto { ApplicationId = 100, StudentUserId = 2, CompanyId = 1 }
            });

        var sut = new PipelineService(repo.Object, elig.Object, logger.Object);

        await Assert.ThrowsAsync<ForbiddenAccessException>(() =>
            sut.GetApplicationDetailAsync(userId: 99, AppRoles.Student, companyId: null, applicationId: 100));
    }

    [Fact]
    public async Task GetApplicationDetail_CrossCompanyRecruiter_ThrowsForbidden()
    {
        var repo = new Mock<IPipelineSpRepository>();
        var elig = new Mock<IEligibilityService>();
        var logger = new Mock<IAppLogger>();

        repo.Setup(r => r.GetApplicationDetailAsync(100, It.IsAny<CancellationToken>()))
            .ReturnsAsync(new ApplicationDetailDto
            {
                Application = new ApplicationDto { ApplicationId = 100, StudentUserId = 2, CompanyId = 1 }
            });

        var sut = new PipelineService(repo.Object, elig.Object, logger.Object);

        await Assert.ThrowsAsync<ForbiddenAccessException>(() =>
            sut.GetApplicationDetailAsync(userId: 50, AppRoles.Recruiter, companyId: 2, applicationId: 100));
    }

    [Fact]
    public async Task ApplyForJob_IneligibleStudent_ThrowsDomainBusinessException()
    {
        var repo = new Mock<IPipelineSpRepository>();
        var elig = new Mock<IEligibilityService>();
        var logger = new Mock<IAppLogger>();

        elig.Setup(e => e.EvaluateStudentForJobAsync(2, 10, It.IsAny<CancellationToken>()))
            .ReturnsAsync(new EligibilityEvaluationDto
            {
                JobId = 10,
                IsEligible = false,
                CanApply = false,
                UnsatisfiedMandatoryConditions = ["CGPA 6.00 is below required 7.50."]
            });

        var sut = new PipelineService(repo.Object, elig.Object, logger.Object);

        var ex = await Assert.ThrowsAsync<DomainBusinessException>(() =>
            sut.ApplyForJobAsync(2, new ApplyJobRequest(10, 1, null), "127.0.0.1"));

        Assert.Contains("CGPA", ex.Message);
        repo.Verify(r => r.CreateApplicationAsync(It.IsAny<ulong>(), It.IsAny<ApplyJobRequest>(), It.IsAny<bool>(), It.IsAny<string?>(), It.IsAny<CancellationToken>()), Times.Never);
    }

    [Fact]
    public async Task OpenRecruiterAuthorizedResume_UnauthorizedResume_ThrowsForbidden()
    {
        var repo = new Mock<IPipelineSpRepository>();
        var elig = new Mock<IEligibilityService>();
        var logger = new Mock<IAppLogger>();

        repo.Setup(r => r.GetRecruiterResumeForDownloadAsync(50, 999, It.IsAny<CancellationToken>()))
            .ReturnsAsync((CampusConnect.API.DTOs.Student.ResumeFileDownloadDto?)null);

        var sut = new PipelineService(repo.Object, elig.Object, logger.Object);

        await Assert.ThrowsAsync<ForbiddenAccessException>(() =>
            sut.OpenRecruiterAuthorizedResumeAsync(50, 999));
    }

    [Fact]
    public async Task UploadResume_FakePdfContent_ThrowsDomainBusinessException()
    {
        var studentRepo = new Mock<IStudentSpRepository>();
        var storage = Options.Create(new FileStorageSettings());
        var env = new Mock<IHostEnvironment>();
        var logger = new Mock<IAppLogger>();
        env.Setup(e => e.ContentRootPath).Returns(Path.GetTempPath());

        var sut = new StudentService(studentRepo.Object, storage, env.Object, logger.Object);

        var bytes = Encoding.UTF8.GetBytes("MZ_NOT_A_PDF_EXECUTABLE");
        await using var stream = new MemoryStream(bytes);
        var formFile = new FormFile(stream, 0, bytes.Length, "file", "malicious.pdf");

        var ex = await Assert.ThrowsAsync<DomainBusinessException>(() =>
            sut.UploadResumeAsync(2, "Fake PDF", formFile, true, "127.0.0.1"));

        Assert.Contains("Invalid PDF", ex.Message);
    }
}
