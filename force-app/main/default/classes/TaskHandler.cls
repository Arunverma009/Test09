public class TaskHandler {
    public static void onlySystemAdminCanDeleteTask (List<Task> newList) 
    {
        profile p = [Select Id, name from Profile where name='System Administrator' LIMIT 1];
        for(Task n: newList)
        {
            if (p.Id != UserInfo.getProfileId()) {
                n.addError('Only System Admin Can delete the task');
                
            }
        }

    }

}