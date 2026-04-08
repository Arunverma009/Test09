import { LightningElement,track} from 'lwc';
import shortenUrl from '@salesforce/apex/BitlyService.shortenUrl';
export default class BitlyServiceAPi extends LightningElement {
    @track longUrl='';
    @track shortUrl='';
    @track error;

    handleChange(event){
        this.longUrl = event.target.value;
        console.log('Long URL:', this.longUrl);
        
    }
    handleShorten(event){
        shortenUrl({ longUrl: this.longUrl })
            .then(result => {
                this.shortUrl = result;
                this.error = undefined;
                console.log('Short URL:', this.shortUrl);
            })
            .catch(error => {
                this.error = error;
                this.shortUrl = undefined;
                console.error('Error shortening URL:', error);
            });

    }
}