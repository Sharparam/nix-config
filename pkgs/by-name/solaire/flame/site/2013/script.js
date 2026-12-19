$('#bg').css({
    height: $(window).height()
});

$('#abg').css({
    height: $(window).height()
});

$('#page1 > h3 > a').click(function(e) {
    e.preventDefault();
    $('#page1').animate({top: 0, opacity: 0}, 'slow', function() {
        $('#page1').hide();
    });
    $('#page2').show().animate({top: '340px', opacity: 1}, 'slow');
});

$('#page2 > p > a').click(function(e) {
    e.preventDefault();
    $('#page2').animate({top: 0, opacity: 0}, 'slow', function() {
        $('#page2').hide();
    });
    $('#page3').show().animate({top: '340px', opacity: 1}, 'slow');
});

$('#page3 > p > a').click(function(e) {
    e.preventDefault();
    $('#page3').animate({top: 0, opacity: 0}, 'slow', function() {
        $('#page3').hide();
    });
    $('#page4').show().animate({top: '340px', opacity: 1}, 'slow');
});

$('#page4 > p > a').click(function(e) {
    e.preventDefault();
    $('#page4').animate({top: 0, opacity: 0}, 'slow', function() {
        $('#page4').hide();
    });
    $('#page5').show().animate({top: '340px', opacity: 1}, 'slow');
});

$('#page5 > p > a').click(function(e) {
    e.preventDefault();
    $('#page5').animate({top: 0, opacity: 0}, 'slow', function() {
        $('#page5').hide();
    });
    $('#page6').show().animate({top: '340px', opacity: 1}, 'slow', function() {
        var processData = function(data) {
            if (data.p == 'jd') {
                $('#jdline').text(data.l);
                $('#jdline').fadeIn(200);
            } else if (data.p == 'turk') {
                $('#turkline').text(data.l);
                $('#turkline').fadeIn(200);
            } else if (data.p == 'both') {
                $('#bothline_turk').text(data.l);
                $('#bothline_jd').fadeIn(200);
                $('#bothline_turk').fadeIn(200);
            }
        };

        var fadeAll = function(data) {
            var delay = data == null ? 1500 : 200;
            $('#jdline').fadeOut(delay);
            $('#turkline').fadeOut(delay);
            $('#bothline_jd').fadeOut(delay);
            $('#bothline_turk').fadeOut(delay);

            if (data == null) {
                $('#turknjdimg').fadeOut(2000);
                $('#twindrimg').fadeIn(2000);
            } else
                setTimeout(function() { processData(data); }, 201);
        };

        var glCallback = function(data) {
            if (data == null) {
                setTimeout(function() { fadeAll(null); }, 2500);
                return;
            }
            
            fadeAll(data);
        };

        startGuyLove(glCallback);
    });
});

$('#giftlink').click(function(e) {
    e.preventDefault();
    stopGuyLove();
    $('#page6').animate({top: 0, opacity: 0}, 'slow', function() {
        $('#page6').hide();
    });
    $('#wrapper').animate({top: 0, opacity: 0}, 'slow', function() {
        $('#wrapper').hide();
        $('#finale').fadeIn(2000, function() {
            // $.get('dispatch.php', function(data)
            // {
            //     $('#emailstatus').text(
            //         data == 'OK' ?
            //             'Check your email for a special surprise!' :
            //             'There was an error sending your gift! :( Please tell Sharparam this: ' + data);
            // })
            $('#emailstatus').text('This was where Disased Flame got sent an email with his gift link!');
            $('#emailstatus').fadeIn(1500);
        });
    });
    $('#bg').fadeOut(1500);
    $('#abg').fadeIn(2000, function() {
        $('#backhallmusic')[0].play();
        $('#aamfplogo').fadeIn(3500);
        setTimeout(function() { $('#walle').fadeIn(2000); }, 9470);
        setTimeout(function() { $('#flur').fadeIn(3000); }, 16500);
        setTimeout(function() { $('#sirfap').fadeIn(3000); }, 23100);
        setTimeout(function() { $('#vijf').fadeIn(3000); }, 29690)
    });
});
