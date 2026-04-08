import { LightningElement } from 'lwc';
import getProfileInfo from '@salesforce/apex/LinkedinIntgration.getProfileInfo';

export default class LinkedinIntegration extends LightningElement {
    user;
    error;

    handleConnect() {
        getProfileInfo()
            .then((result) => {
                try {
                    this.user = JSON.parse(result);
                   console.log('this.user', JSON.stringify(this.user, null, 2));

                    this.error = null;
                } catch (e) {
                    this.user = null;
                    console.log('@@User parsing error', this.user);
                    this.error = 'Error parsing LinkedIn response';
                }
            })
            .catch((err) => {
                this.user = null;
                this.error = err.body?.message || 'Unknown error';
            });
    }
}