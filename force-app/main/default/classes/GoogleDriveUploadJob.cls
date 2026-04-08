public class GoogleDriveUploadJob implements Queueable, Database.AllowsCallouts {
    List<Id> docIds;

    public GoogleDriveUploadJob(List<Id> docIds) {
        this.docIds = docIds;
    }

    public void execute(QueueableContext context) {
        for (Id docId : docIds) {
            ContentVersion ver = [
                SELECT VersionData, Title, FileExtension
                FROM ContentVersion
                WHERE ContentDocumentId = :docId
                ORDER BY CreatedDate DESC
                LIMIT 1
            ];

            String fileName = ver.Title + '.' + ver.FileExtension;
            Blob fileBlob = ver.VersionData;

            // Call your existing method
            GoogleDriveIntegration.uploadFile(fileName, 'application/pdf', fileBlob);
        }
    }
}