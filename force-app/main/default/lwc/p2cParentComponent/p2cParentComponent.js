import { LightningElement } from 'lwc';
import cr1 from '@salesforce/resourceUrl/cr1';
import cr2 from '@salesforce/resourceUrl/cr2';
import cr3 from '@salesforce/resourceUrl/cr3';

export default class P2cParentComponent extends LightningElement {
    images = [
            {
                src: cr1,
                header: 'First Card',
                description: 'First card description.',
                alternativeText: 'First card accessible description.',
                href: 'https://www.example.com',
            },
            {
                src: cr2,
                header: 'Second Card',
                description: 'Second card description.',
                alternativeText: 'Second card accessible description.',
                href: 'https://www.example.com',
            },
            {
                src: cr3,
                header: 'Third Card',
                description: 'Third card description.',
                alternativeText: 'Third card accessible description.',
                href: 'https://www.example.com',
            },
    ]
    percentage =10;
    handleKey(event)
    {
        this.percentage=event.target.value;
        if(event.target.value > 100){
            var temp = this.template.querySelector('lightning-input')
            if(temp){
                temp.setCustomValidity('Percentage cannot be exceed more than 100');
                temp.reportValidity()
            }
        }else{
            var temp = this.template.querySelector('lightning-input')
            if(temp){
                temp.setCustomValidity('');
                temp.reportValidity()
            }
        }
    }
}