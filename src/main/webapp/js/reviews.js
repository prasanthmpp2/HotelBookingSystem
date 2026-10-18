document.addEventListener('submit', function(e){
    const form = e.target;
    if (!form || form.getAttribute('action') !== 'review') return;
    e.preventDefault();

    const formData = new FormData(form);
    const bookingId = formData.get('bookingId');
    const roomId = formData.get('roomId');
    const rating = formData.get('rating');
    const comment = formData.get('comment');
    const csrf = formData.get('csrfToken');

    if (!rating) {
        alert('Please select a rating.');
        return;
    }

    const payload = new URLSearchParams();
    payload.append('bookingId', bookingId);
    payload.append('roomId', roomId);
    payload.append('rating', rating);
    payload.append('comment', comment || '');
    payload.append('csrfToken', csrf || '');

    fetch(form.action, {
        method: 'POST',
        headers: {
            'Content-Type': 'application/x-www-form-urlencoded'
        },
        body: payload.toString()
    }).then(res => {
        if (res.redirected) {
            // follow redirect
            window.location = res.url;
            return;
        }
        // on success, hide form and show message
        const container = document.getElementById('review-form-' + bookingId);
        if (container) {
            container.innerHTML = '<div class="success">Thanks for your review!</div>';
        } else {
            alert('Review submitted.');
        }
    }).catch(err => {
        console.error(err);
        alert('Failed to submit review.');
    });
});
