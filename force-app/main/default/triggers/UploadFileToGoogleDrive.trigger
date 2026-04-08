trigger UploadFileToGoogleDrive on ContentDocumentLink (after insert) {
    Set<Id> docIds = new Set<Id>();

    for (ContentDocumentLink link : Trigger.new) {
        docIds.add(link.ContentDocumentId);
    }

    if (!docIds.isEmpty()) {
        System.enqueueJob(new GoogleDriveUploadJob(new List<Id>(docIds)));
    }
}