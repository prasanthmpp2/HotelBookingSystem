document.addEventListener("DOMContentLoaded", function () {

    const today = new Date();

    const year = today.getFullYear();

    const month =
        String(today.getMonth() + 1).padStart(2, "0");

    const day =
        String(today.getDate()).padStart(2, "0");

    const todayString =
        `${year}-${month}-${day}`;

    const checkIn =
        document.querySelector(
            'input[name="checkIn"]'
        );

    const checkOut =
        document.querySelector(
            'input[name="checkOut"]'
        );


    if (checkIn) {

        checkIn.min = todayString;

        checkIn.addEventListener(
            "change",
            function () {

                checkOut.min =
                    checkIn.value;

                if (
                    checkOut.value &&
                    checkOut.value <= checkIn.value
                ) {

                    checkOut.value = "";

                }

            }
        );
    }


    if (checkOut) {

        checkOut.min = todayString;

    }

});