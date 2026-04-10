trigger AccountTrigger on Account (Before insert,Before Update, After insert,After update,Before Delete) {

  if(Trigger.isAfter && Trigger.isInsert)
  {
    //AccountHandler.creatAssociatedContact(Trigger.new);
    //AccountHandler.createRelatedContactToAccount(Trigger.new);
    //AccountHandler.createRelatedContact(Trigger.new);
    //AccountHandler.createRelatedOpportunity(Trigger.new); 
    //  AccountHandler.createRelatedContandOpp(Trigger.new);
    //  AccountHandler.shareRecordToStandardUser(Trigger.new);

      
      
   } 
   if(Trigger.isAfter && Trigger.isUpdate)
   {
    // AccountHandler.updatePhoneOnRelContact(Trigger.new,Trigger.oldMap);
    // AccountHandler.updateMailingAddressRelContact(Trigger.new,Trigger.OldMap);
    // AccountHandler.updateAllOppStage(Trigger.new,Trigger.oldMap);
     //  AccountHandler.changeAccountOwner(Trigger.new,Trigger.OldMap);
      //AccountHandler.changeAccountTypeSendEmail(Trigger.new,Trigger.oldMap);
        AccountcontactUpdate.updateContactCountry(Trigger.new,Trigger.oldMap);
    
   }
    if(Trigger.isAfter && (Trigger.isUpdate||Trigger.isInsert))
   {
    // AccountHandler.numberOfContacts(Trigger.new);
   }
    if(Trigger.isBefore && (Trigger.isInsert || Trigger.isUpdate))
   {
    //AccountHandler.updateField(Trigger.new);
    //AccountHandler.copyBillingToShippingAddress(Trigger.new);
      
   }
   if(Trigger.isBefore && Trigger.isUpdate)
   {
     //AccountHandler.updatePhoneInDescription(Trigger.new,Trigger.oldMap);
     //Accounthandler.updatePhone(Trigger.new,Trigger.oldMap);
    // AccountHandler.restrictAccount(Trigger.newMap,Trigger.oldMap);
       AccountHandler.presentActiveCheck(Trigger.newMap,Trigger.oldMap);
   }
   if(Trigger.isBefore && Trigger.isDelete)
   {
       //AccountHandler.preventDeletionOfActiveAccount(Trigger.old);
       //AccountHandler.preventDelofAccountCreatedDate(Trigger.old);
       //AccountHandler.preventDelofAccountOnlySystemAdmin(Trigger.old);
       //AccountHandler.preventDelIfRelOpportunity(Trigger.old);
       //AccountHandler.preventDelIfRelatedCase(Trigger.old);
   }
}