import { LightningElement } from 'lwc';

export default class VlcCustomEvent extends LightningElement {
    handleIncrease(event)
    {
        this.dispatchEvent(new CustomEvent('increase',{
            bubbles:true,
            detail: {message:'Volume is increased'}
        }))
    }
    handleDecrease(event)
    {
        const eve = new CustomEvent('decrease',{
            bubbles:true,
            detail:{message:'Volume is decreased'}

        })
        this.dispatchEvent(eve);
    }
}