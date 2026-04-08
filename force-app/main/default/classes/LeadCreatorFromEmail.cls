global class LeadCreatorFromEmail implements Messaging.InboundEmailHandler {
    global Messaging.InboundEmailResult handleInboundEmail(Messaging.InboundEmail email, Messaging.InboundEnvelope envelope) {
        Messaging.InboundEmailResult result = new Messaging.InboundEmailResult();
        try {
            // Extract fields from the email
            String subject = email.subject != null ? email.subject : 'No Subject';
            String plainTextBody = email.plainTextBody != null ? email.plainTextBody : '';
            String fromAddress = envelope.fromAddress;
            
            // Parse body for data
            String name = '';
            String company = '';
            String phone = '';
            
            if (plainTextBody != '') {
                // Split by line breaks instead of commas
                List<String> lines = plainTextBody.split('\n');
                
                for (String line : lines) {
                    line = line.trim(); // Remove leading/trailing whitespace
                    
                    // Check each line for the field label (case-insensitive)
                    if (line.toLowerCase().startsWith('name:')) {
                        name = extractValue(line);
                    } else if (line.toLowerCase().startsWith('company:')) {
                        company = extractValue(line);
                    } else if (line.toLowerCase().startsWith('phone:')) {
                        phone = extractValue(line);
                    }
                }
            }
            
            // Split name into First and Last
            String firstName = '';
            String lastName = '';
            if (name != '') {
                List<String> nameParts = name.trim().split('\\s+'); // Split by any whitespace
                if (nameParts.size() > 1) {
                    firstName = nameParts[0];
                    // Join remaining parts as last name (handles middle names)
                    List<String> lastNameParts = new List<String>();
                    for (Integer i = 1; i < nameParts.size(); i++) {
                        lastNameParts.add(nameParts[i]);
                    }
                    lastName = String.join(lastNameParts, ' ');
                } else if (nameParts.size() == 1) {
                    lastName = nameParts[0];
                }
            }
            
            // Create Lead
            Lead newLead = new Lead(
                FirstName = firstName != '' ? firstName : null,
                LastName = lastName != '' ? lastName : 'Unknown',
                Company = company != '' ? company : 'Unknown Company',
                Email = fromAddress,
                Phone = phone != '' ? phone : null,
                Status = 'New',
                LeadSource = 'Email',
                Description = 'Lead created from email: ' + subject + '\n\nOriginal Body:\n' + plainTextBody
            );
            
            insert newLead;
            
            result.success = true;
            //result.message = 'Lead created successfully: ' + newLead.Id;
            
        } catch (Exception e) {
            result.success = false;
            result.message = 'Error creating lead: ' + e.getMessage();
            System.debug('Error details: ' + e.getStackTraceString());
        }
        
        return result;
    }
    
    // Helper method to extract value after colon
    private String extractValue(String line) {
        if (line.contains(':')) {
            String value = line.substring(line.indexOf(':') + 1).trim();
            return value != '' ? value : null;
        }
        return null;
    }
}