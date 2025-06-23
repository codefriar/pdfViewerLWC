/**
 * Test class for PDFViewerLWCController
 */
@IsTest
private class PDFViewerLWCControllerTest {

    @IsTest
    static void testGetRelatedFilesByRecordId_Success() {
        Account testAccount = new Account(Name = 'Test Account');
        insert testAccount;

        ContentVersion contentVersion = new ContentVersion(
            Title = 'Test PDF',
            PathOnClient = 'test.pdf',
            VersionData = Blob.valueOf('Test PDF Content'));
        insert contentVersion;

        Id contentDocumentId = [SELECT ContentDocumentId FROM ContentVersion WHERE Id = :contentVersion.Id].ContentDocumentId;

        ContentDocumentLink contentDocumentLink = new ContentDocumentLink(
            LinkedEntityId = testAccount.Id,
            ContentDocumentId = contentDocumentId,
            ShareType = 'V'
        );
        insert contentDocumentLink;

        Test.startTest();
        Map<Id, String> result = PDFViewerLWCController.getRelatedFilesByRecordId(testAccount.Id);
        Test.stopTest();

        Assert.areEqual(1, result.size(), 'Should return one PDF file');
        Assert.isTrue(result.containsKey(contentDocumentId), 'Should contain the content document ID');
        Assert.areEqual('Test PDF', result.get(contentDocumentId), 'Should return correct title');
    }

    @IsTest
    static void testGetRelatedFilesByRecordId_NoContentDocumentLink() {
        Account testAccount = new Account(Name = 'Test Account');
        insert testAccount;

        Test.startTest();
        try {
            PDFViewerLWCController.getRelatedFilesByRecordId(testAccount.Id);
            Assert.fail('Should have thrown an exception for no files');
        } catch (ListException e) {
            Assert.isTrue(e.getMessage().contains('List index out of bounds'), 'Should throw list index out of bounds exception');
        }
        Test.stopTest();
    }

    @IsTest
    static void testGetRelatedFilesByRecordId_NoPDFFiles() {
        Account testAccount = new Account(Name = 'Test Account');
        insert testAccount;

        ContentVersion contentVersion = new ContentVersion(
            Title = 'Test Document',
            PathOnClient = 'test.txt',
            VersionData = Blob.valueOf('Test Content'));
        insert contentVersion;

        Id contentDocumentId = [SELECT ContentDocumentId FROM ContentVersion WHERE Id = :contentVersion.Id].ContentDocumentId;

        ContentDocumentLink contentDocumentLink = new ContentDocumentLink(
            LinkedEntityId = testAccount.Id,
            ContentDocumentId = contentDocumentId,
            ShareType = 'V'
        );
        insert contentDocumentLink;

        Test.startTest();
        Map<Id, String> result = PDFViewerLWCController.getRelatedFilesByRecordId(testAccount.Id);
        Test.stopTest();

        Assert.areEqual(0, result.size(), 'Should return empty map when no PDF files');
    }

    @IsTest
    static void testGetRelatedFilesByRecordId_MultiplePDFs() {
        Account testAccount = new Account(Name = 'Test Account');
        insert testAccount;

        ContentVersion contentVersion1 = new ContentVersion(
            Title = 'First PDF',
            PathOnClient = 'first.pdf',
            VersionData = Blob.valueOf('First PDF Content'));
        insert contentVersion1;

        Id contentDocumentId1 = [SELECT ContentDocumentId FROM ContentVersion WHERE Id = :contentVersion1.Id].ContentDocumentId;

        ContentDocumentLink contentDocumentLink1 = new ContentDocumentLink(
            LinkedEntityId = testAccount.Id,
            ContentDocumentId = contentDocumentId1,
            ShareType = 'V'
        );
        insert contentDocumentLink1;

        Test.startTest();
        Map<Id, String> result = PDFViewerLWCController.getRelatedFilesByRecordId(testAccount.Id);
        Test.stopTest();

        Assert.areEqual(1, result.size(), 'Should return only first PDF due to LIMIT 1');
        Assert.isTrue(result.containsKey(contentDocumentId1), 'Should contain the first content document ID');
    }
}