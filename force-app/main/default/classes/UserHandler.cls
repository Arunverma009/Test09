public class UserHandler {
    public static void publicGroupAdd(List<User> newList)
    {
        Group adminsGroup = [SELECT Id FROM Group WHERE Name = 'Admins' LIMIT 1];
        System.debug('adminsGroup'+adminsGroup);
        List<GroupMember> groupMembers = new List<GroupMember>();

        for(User u : newList) 
        {
            System.debug('each user'+u);
        if (u.IsActive) 
        //  && u.Profile.Name == 'System Administrator'
          {
            GroupMember gm = new GroupMember();
            gm.GroupId = adminsGroup.Id;
            gm.UserOrGroupId = u.Id;
            groupMembers.add(gm);
            System.debug('gm ==>' +gm);
            System.debug('groupMembers ===>' +groupMembers);
         }
        }
        if (!groupMembers.isEmpty()) {
            insert groupMembers;
        }
    }
   
}