public with sharing class QuoteEditor {

    // =================================================
    // GET QUOTE LINES
    // =================================================
    @AuraEnabled(cacheable=true)
    public static List<QuoteLineDTO> getQuoteLines(Id quoteId) {

        List<QuoteLineItem> lines = [
            SELECT Id,
                   QuoteId,
                   Quantity,
                   UnitPrice,
                   ListPrice,
                   UnitCost,
                   TotalPrice,
                   Discount,
                   Subtotal,
                   Margin,
                   EXT_Price__c,
                   MarginAmount,
                   Of_List_Price__c,
                   PartNumber__c,
                   Description__c,
                   Manufacturer__c,

                   PricebookEntry.Product2.Name,

                   QuoteLineGroupId,
                   QuoteLineGroup.Name,
                   CreatedDate
            FROM QuoteLineItem
            WHERE QuoteId = :quoteId
            ORDER BY CreatedDate DESC, LineNumber ASC
        ];

        List<QuoteLineDTO> result = new List<QuoteLineDTO>();

        for (QuoteLineItem qli : lines) {

            QuoteLineDTO dto = new QuoteLineDTO();

            dto.Id = qli.Id;
            dto.ProductName = qli.PricebookEntry.Product2.Name;

            dto.PartNumber = qli.PartNumber__c;
            dto.Description = qli.Description__c;
            dto.Manufacturer = qli.Manufacturer__c;

            dto.ListPrice = qli.ListPrice;
            dto.UnitCost  = qli.UnitCost;
            dto.Quantity  = qli.Quantity;
            dto.UnitPrice = qli.UnitPrice;


            dto.ExtPrice       = qli.EXT_Price__c;
            dto.MarginAmount  = qli.MarginAmount;
            dto.Margin        = qli.Margin;
            dto.PercentOffList = qli.Of_List_Price__c;

            dto.Subtotal   = qli.Subtotal;
            dto.TotalPrice = qli.TotalPrice;

            dto.QuoteLineGroupId = qli.QuoteLineGroupId;
            dto.QuoteLineGroupName =
                qli.QuoteLineGroup != null
                    ? qli.QuoteLineGroup.Name
                    : 'Ungrouped';

            result.add(dto);
        }

        return result;
    }

    // =================================================
    // BULK UPDATE
    // =================================================
    @AuraEnabled
    public static String bulkUpdateQuoteLines(String draftValuesJson) {

        try {

            List<Object> draftList =
                (List<Object>)JSON.deserializeUntyped(draftValuesJson);

            if (draftList.isEmpty()) return 'No changes';

            List<QuoteLineItem> toUpdate = new List<QuoteLineItem>();

            for (Object obj : draftList) {

                Map<String,Object> draft = (Map<String,Object>)obj;

                String idStr = String.valueOf(draft.get('Id'));

                // Skip group header rows
                if (idStr.startsWith('group-')) continue;

                QuoteLineItem qli = new QuoteLineItem(Id = (Id)idStr);
                Boolean changed = false;

                if (draft.containsKey('Quantity')) {
                    qli.Quantity =
                        Decimal.valueOf(String.valueOf(draft.get('Quantity')));
                    changed = true;
                }

                if (draft.containsKey('SalesPrice')) {
                    qli.UnitPrice =
                        Decimal.valueOf(String.valueOf(draft.get('SalesPrice')));
                    changed = true;
                }

                if (draft.containsKey('Discount')) {
                    qli.Discount =
                        Decimal.valueOf(String.valueOf(draft.get('Discount')));
                    changed = true;
                }

                if (draft.containsKey('UnitCost')) {
                    qli.UnitCost =
                        Decimal.valueOf(String.valueOf(draft.get('UnitCost')));
                    changed = true;
                }
               
                if (draft.containsKey('Description')) {
                    qli.Description__c =
                     String.valueOf(draft.get('Description'));
                    changed = true;
               }

                if (changed) {
                    toUpdate.add(qli);
                }
            }

            if (!toUpdate.isEmpty())
                update toUpdate;

            return 'Success';

        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }

    // =================================================
    // BULK DELETE
    // =================================================
    @AuraEnabled
    public static String bulkDeleteQuoteLines(List<Id> quoteLineIds) {

        delete [
            SELECT Id
            FROM QuoteLineItem
            WHERE Id IN :quoteLineIds
        ];

        return 'Deleted';
    }

    // =================================================
    // SEARCH PRODUCTS
    // =================================================
    @AuraEnabled(cacheable=true)
    public static List<ProductDTO> searchProducts(
        Id quoteId,
        String searchKey
    ) {

        List<ProductDTO> results = new List<ProductDTO>();

        if (String.isBlank(searchKey))
            return results;

        for (Product2 p : [
            SELECT Id, Name, ProductCode
            FROM Product2
            WHERE IsActive = true
            AND Name LIKE :('%' + searchKey + '%')
            LIMIT 50
        ]) {
            results.add(new ProductDTO(p));
        }

        return results;
    }

    // =================================================
    // ADD PRODUCTS
    // =================================================
    @AuraEnabled
    public static Integer addProductsToQuote(
        Id quoteId,
        List<Id> productIds
    ) {

        Quote q =
            [SELECT Id, Pricebook2Id FROM Quote WHERE Id = :quoteId LIMIT 1];

        if (q.Pricebook2Id == null) {
            Pricebook2 stdPb =
                [SELECT Id FROM Pricebook2 WHERE IsStandard = true LIMIT 1];
            q.Pricebook2Id = stdPb.Id;
            update q;
        }

        Map<Id, PricebookEntry> pbes = new Map<Id, PricebookEntry>();

        for (PricebookEntry pbe :
            [SELECT Id, Product2Id, UnitPrice
             FROM PricebookEntry
             WHERE Pricebook2Id = :q.Pricebook2Id
             AND Product2Id IN :productIds]) {

            pbes.put(pbe.Product2Id, pbe);
        }

        List<QuoteLineItem> inserts = new List<QuoteLineItem>();

        for (Id pid : productIds) {

            if (!pbes.containsKey(pid)) continue;

            inserts.add(
                new QuoteLineItem(
                    QuoteId = quoteId,
                    PricebookEntryId = pbes.get(pid).Id,
                    Quantity = 1,
                    UnitPrice = pbes.get(pid).UnitPrice
                )
            );
        }

        if (!inserts.isEmpty())
            insert inserts;

        return inserts.size();
    }

    // =================================================
    // CREATE GROUP
    // =================================================
    @AuraEnabled
    public static void createQuoteLineGroup(
        Id quoteId,
        String groupName,
        List<Id> quoteLineIds
    ) {

        QuoteLineGroup qlg =
            new QuoteLineGroup(
                Name = groupName,
                QuoteId = quoteId
            );

        insert qlg;

        moveQuoteLinesToGroup(qlg.Id, quoteLineIds);
    }

    // =================================================
    // MOVE TO GROUP
    // =================================================
    @AuraEnabled
    public static void moveQuoteLinesToGroup(
        Id groupId,
        List<Id> quoteLineIds
    ) {

        List<QuoteLineItem> qlis = [
            SELECT Id
            FROM QuoteLineItem
            WHERE Id IN :quoteLineIds
        ];

        for (QuoteLineItem q : qlis) {
            q.QuoteLineGroupId = groupId;
        }

        update qlis;
    }

    // =================================================
    // GET GROUPS
    // =================================================
    @AuraEnabled(cacheable=true)
    public static List<QuoteGroupDTO> getQuoteGroups(Id quoteId) {

        List<QuoteGroupDTO> result = new List<QuoteGroupDTO>();

        for (QuoteLineGroup g : [
            SELECT Id, Name
            FROM QuoteLineGroup
            WHERE QuoteId = :quoteId
            ORDER BY Name
        ]) {
            result.add(new QuoteGroupDTO(g));
        }

        return result;
    }

    // =================================================
    // UPDATE GROUP SUMMARY
    // =================================================
    @AuraEnabled
    public static void updateGroupSummarySubtotals(Id quoteId) {

        List<AggregateResult> results = [
            SELECT QuoteLineGroupId grpId,
                   SUM(Subtotal) total
            FROM QuoteLineItem
            WHERE QuoteId = :quoteId
            AND QuoteLineGroupId != null
            GROUP BY QuoteLineGroupId
        ];

        if (results.isEmpty()) return;

        Map<Id, Decimal> totalsByGroup = new Map<Id, Decimal>();

        for (AggregateResult ar : results) {
            totalsByGroup.put(
                (Id) ar.get('grpId'),
                (Decimal) ar.get('total')
            );
        }

        List<QuoteLineGroup> groupsToUpdate = [
            SELECT Id, SummarySubtotal
            FROM QuoteLineGroup
            WHERE Id IN :totalsByGroup.keySet()
        ];

        for (QuoteLineGroup g : groupsToUpdate) {
            g.SummarySubtotal = totalsByGroup.get(g.Id);
        }

        update groupsToUpdate;
    }

    // =================================================
    // UNGROUP
    // =================================================
    @AuraEnabled
    public static void ungroupQuoteLines(List<Id> quoteLineIds) {

        List<QuoteLineItem> qlis = [
            SELECT Id
            FROM QuoteLineItem
            WHERE Id IN :quoteLineIds
        ];

        for (QuoteLineItem q : qlis) {
            q.QuoteLineGroupId = null;
        }

        update qlis;
    }

    // =================================================
    // DTOs
    // =================================================
    public class QuoteLineDTO {

        @AuraEnabled public Id Id;
        @AuraEnabled public String ProductName;

        @AuraEnabled public String PartNumber;
        @AuraEnabled public String Description;
        @AuraEnabled public String Manufacturer;

        @AuraEnabled public Decimal ListPrice;
        @AuraEnabled public Decimal UnitCost;
        @AuraEnabled public Decimal Quantity;
        @AuraEnabled public Decimal UnitPrice;


        @AuraEnabled public Decimal ExtPrice;

        @AuraEnabled public Decimal MarginAmount;
        @AuraEnabled public Decimal Margin;
        @AuraEnabled public Decimal PercentOffList;

        @AuraEnabled public Decimal Subtotal;
        @AuraEnabled public Decimal TotalPrice;

        @AuraEnabled public Id QuoteLineGroupId;
        @AuraEnabled public String QuoteLineGroupName;
    }

    public class ProductDTO {

        @AuraEnabled public Id Id;
        @AuraEnabled public String Name;
        @AuraEnabled public String ProductCode;

        public ProductDTO(Product2 p) {
            Id = p.Id;
            Name = p.Name;
            ProductCode = p.ProductCode;
        }
    }

    public class QuoteGroupDTO {

        @AuraEnabled public Id Id;
        @AuraEnabled public String Name;

        public QuoteGroupDTO(QuoteLineGroup qlg) {
            Id = qlg.Id;
            Name = qlg.Name;
        }
    }
}