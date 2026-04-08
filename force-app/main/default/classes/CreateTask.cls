public with sharing class CreateTask {
    public static void  opportunityStageChangedCreateTask(List<Opportunity> oppList) {
        List<Task> newTaskList = new List<Task>();
        for(Opportunity opp:oppList){
            if(opp.StageName=='Closed Won'){
                Task newTask = new Task();
                newTask.Subject = 'Follow Up Test Task';
                newTask.Status ='Not Started';  
                newTask.WhatId=opp.Id;
                newTask.OwnerId = UserInfo.getUserId();
                newTaskList.add(newTask);
              }
        }
        if(!newTaskList.isEmpty())
        {
            insert newTaskList;
        
        }
     
    }
}