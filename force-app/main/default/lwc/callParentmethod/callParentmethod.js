import { LightningElement } from 'lwc';

export default class CallParentmethod extends LightningElement {
    handleSubmit(event)
    {
      this.dispatchEvent(new CustomEvent('call'));
    }
}