import { LightningElement } from 'lwc';

export default class VlcParentEvent extends LightningElement {
     vol=10;
     message;
    
     handleIncrease(event)
     {
        if(this.vol<100)
        {
            this.vol = this.vol+1;
            this.message= event.detail.message;
        }
     }
     handleDecrease(event)
     {
        console.log('Event==>',(event.detail));
        if(this.vol<100)
            {
                this.vol = this.vol-1;
                this.message= event.detail.message;
                console.log('child message',this.message);
            }

     }
}