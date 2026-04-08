trigger AccountNamedChangedTrigger on Account (before update) {
    if(Trigger.isbefore && Trigger.isupdate){
        AccountNameChanged.NamedChanged(Trigger.new,Trigger.oldMap);
    }

}