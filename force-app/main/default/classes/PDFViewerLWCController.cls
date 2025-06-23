/**
 * Created by kpoorman on 6/21/25.
 */

public with sharing class PDFViewerLWCController {
    @AuraEnabled(Cacheable=true)
    public static Map<Id, String> getRelatedFilesByRecordId(Id recordId) {
        Map<Id, String> mapIdTitle = new Map<Id, String>();

        // Get record file IDs
        List<ContentDocumentLink> files = [SELECT ContentDocumentId FROM ContentDocumentLink WHERE LinkedEntityId = :recordId WITH USER_MODE LIMIT 1];
        Id fileId = files[0].ContentDocumentId;

        // Filter PDF files
        List<ContentVersion> docs = [SELECT ContentDocumentId, FileExtension, Title
        FROM ContentVersion WHERE ContentDocumentId = :fileId AND FileExtension='pdf' WITH USER_MODE LIMIT 1];
        if (docs.size() > 0) {
            mapIdTitle.put(docs[0].ContentDocumentId, docs[0].Title);
        }

        return mapIdTitle;
    }
}