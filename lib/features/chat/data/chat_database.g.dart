// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'chat_database.dart';

// ignore_for_file: type=lint
class $MessagesTable extends Messages
    with TableInfo<$MessagesTable, MessageRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MessagesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _roomIdMeta = const VerificationMeta('roomId');
  @override
  late final GeneratedColumn<String> roomId = GeneratedColumn<String>(
    'room_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _conversationKeyMeta = const VerificationMeta(
    'conversationKey',
  );
  @override
  late final GeneratedColumn<String> conversationKey = GeneratedColumn<String>(
    'conversation_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _senderIdMeta = const VerificationMeta(
    'senderId',
  );
  @override
  late final GeneratedColumn<String> senderId = GeneratedColumn<String>(
    'sender_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _senderNicknameMeta = const VerificationMeta(
    'senderNickname',
  );
  @override
  late final GeneratedColumn<String> senderNickname = GeneratedColumn<String>(
    'sender_nickname',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _senderPetMeta = const VerificationMeta(
    'senderPet',
  );
  @override
  late final GeneratedColumn<String> senderPet = GeneratedColumn<String>(
    'sender_pet',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _mineMeta = const VerificationMeta('mine');
  @override
  late final GeneratedColumn<bool> mine = GeneratedColumn<bool>(
    'mine',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("mine" IN (0, 1))',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<MessageKind, String> kind =
      GeneratedColumn<String>(
        'kind',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<MessageKind>($MessagesTable.$converterkind);
  static const VerificationMeta _phraseIdMeta = const VerificationMeta(
    'phraseId',
  );
  @override
  late final GeneratedColumn<String> phraseId = GeneratedColumn<String>(
    'phrase_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _srcLangMeta = const VerificationMeta(
    'srcLang',
  );
  @override
  late final GeneratedColumn<String> srcLang = GeneratedColumn<String>(
    'src_lang',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bodyMeta = const VerificationMeta('body');
  @override
  late final GeneratedColumn<String> body = GeneratedColumn<String>(
    'body',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _clientMsgIdMeta = const VerificationMeta(
    'clientMsgId',
  );
  @override
  late final GeneratedColumn<String> clientMsgId = GeneratedColumn<String>(
    'client_msg_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _polishRequestedMeta = const VerificationMeta(
    'polishRequested',
  );
  @override
  late final GeneratedColumn<bool> polishRequested = GeneratedColumn<bool>(
    'polish_requested',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("polish_requested" IN (0, 1))',
    ),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deliveryIdMeta = const VerificationMeta(
    'deliveryId',
  );
  @override
  late final GeneratedColumn<String> deliveryId = GeneratedColumn<String>(
    'delivery_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _targetLangMeta = const VerificationMeta(
    'targetLang',
  );
  @override
  late final GeneratedColumn<String> targetLang = GeneratedColumn<String>(
    'target_lang',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _baseTextMeta = const VerificationMeta(
    'baseText',
  );
  @override
  late final GeneratedColumn<String> baseText = GeneratedColumn<String>(
    'base_text',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<TranslationStatus?, String>
  translation = GeneratedColumn<String>(
    'translation',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  ).withConverter<TranslationStatus?>($MessagesTable.$convertertranslationn);
  static const VerificationMeta _polishedTextMeta = const VerificationMeta(
    'polishedText',
  );
  @override
  late final GeneratedColumn<String> polishedText = GeneratedColumn<String>(
    'polished_text',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<PolishStatus?, String> polish =
      GeneratedColumn<String>(
        'polish',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<PolishStatus?>($MessagesTable.$converterpolishn);
  @override
  List<GeneratedColumn> get $columns => [
    id,
    roomId,
    conversationKey,
    senderId,
    senderNickname,
    senderPet,
    mine,
    kind,
    phraseId,
    srcLang,
    body,
    clientMsgId,
    polishRequested,
    createdAt,
    deliveryId,
    targetLang,
    baseText,
    translation,
    polishedText,
    polish,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'messages';
  @override
  VerificationContext validateIntegrity(
    Insertable<MessageRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('room_id')) {
      context.handle(
        _roomIdMeta,
        roomId.isAcceptableOrUnknown(data['room_id']!, _roomIdMeta),
      );
    } else if (isInserting) {
      context.missing(_roomIdMeta);
    }
    if (data.containsKey('conversation_key')) {
      context.handle(
        _conversationKeyMeta,
        conversationKey.isAcceptableOrUnknown(
          data['conversation_key']!,
          _conversationKeyMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_conversationKeyMeta);
    }
    if (data.containsKey('sender_id')) {
      context.handle(
        _senderIdMeta,
        senderId.isAcceptableOrUnknown(data['sender_id']!, _senderIdMeta),
      );
    } else if (isInserting) {
      context.missing(_senderIdMeta);
    }
    if (data.containsKey('sender_nickname')) {
      context.handle(
        _senderNicknameMeta,
        senderNickname.isAcceptableOrUnknown(
          data['sender_nickname']!,
          _senderNicknameMeta,
        ),
      );
    }
    if (data.containsKey('sender_pet')) {
      context.handle(
        _senderPetMeta,
        senderPet.isAcceptableOrUnknown(data['sender_pet']!, _senderPetMeta),
      );
    }
    if (data.containsKey('mine')) {
      context.handle(
        _mineMeta,
        mine.isAcceptableOrUnknown(data['mine']!, _mineMeta),
      );
    } else if (isInserting) {
      context.missing(_mineMeta);
    }
    if (data.containsKey('phrase_id')) {
      context.handle(
        _phraseIdMeta,
        phraseId.isAcceptableOrUnknown(data['phrase_id']!, _phraseIdMeta),
      );
    }
    if (data.containsKey('src_lang')) {
      context.handle(
        _srcLangMeta,
        srcLang.isAcceptableOrUnknown(data['src_lang']!, _srcLangMeta),
      );
    } else if (isInserting) {
      context.missing(_srcLangMeta);
    }
    if (data.containsKey('body')) {
      context.handle(
        _bodyMeta,
        body.isAcceptableOrUnknown(data['body']!, _bodyMeta),
      );
    } else if (isInserting) {
      context.missing(_bodyMeta);
    }
    if (data.containsKey('client_msg_id')) {
      context.handle(
        _clientMsgIdMeta,
        clientMsgId.isAcceptableOrUnknown(
          data['client_msg_id']!,
          _clientMsgIdMeta,
        ),
      );
    }
    if (data.containsKey('polish_requested')) {
      context.handle(
        _polishRequestedMeta,
        polishRequested.isAcceptableOrUnknown(
          data['polish_requested']!,
          _polishRequestedMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_polishRequestedMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('delivery_id')) {
      context.handle(
        _deliveryIdMeta,
        deliveryId.isAcceptableOrUnknown(data['delivery_id']!, _deliveryIdMeta),
      );
    }
    if (data.containsKey('target_lang')) {
      context.handle(
        _targetLangMeta,
        targetLang.isAcceptableOrUnknown(data['target_lang']!, _targetLangMeta),
      );
    }
    if (data.containsKey('base_text')) {
      context.handle(
        _baseTextMeta,
        baseText.isAcceptableOrUnknown(data['base_text']!, _baseTextMeta),
      );
    }
    if (data.containsKey('polished_text')) {
      context.handle(
        _polishedTextMeta,
        polishedText.isAcceptableOrUnknown(
          data['polished_text']!,
          _polishedTextMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MessageRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MessageRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      roomId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}room_id'],
      )!,
      conversationKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}conversation_key'],
      )!,
      senderId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sender_id'],
      )!,
      senderNickname: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sender_nickname'],
      ),
      senderPet: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sender_pet'],
      ),
      mine: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}mine'],
      )!,
      kind: $MessagesTable.$converterkind.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}kind'],
        )!,
      ),
      phraseId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}phrase_id'],
      ),
      srcLang: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}src_lang'],
      )!,
      body: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}body'],
      )!,
      clientMsgId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}client_msg_id'],
      ),
      polishRequested: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}polish_requested'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      deliveryId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}delivery_id'],
      ),
      targetLang: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}target_lang'],
      ),
      baseText: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}base_text'],
      ),
      translation: $MessagesTable.$convertertranslationn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}translation'],
        ),
      ),
      polishedText: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}polished_text'],
      ),
      polish: $MessagesTable.$converterpolishn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}polish'],
        ),
      ),
    );
  }

  @override
  $MessagesTable createAlias(String alias) {
    return $MessagesTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<MessageKind, String, String> $converterkind =
      const EnumNameConverter<MessageKind>(MessageKind.values);
  static JsonTypeConverter2<TranslationStatus, String, String>
  $convertertranslation = const EnumNameConverter<TranslationStatus>(
    TranslationStatus.values,
  );
  static JsonTypeConverter2<TranslationStatus?, String?, String?>
  $convertertranslationn = JsonTypeConverter2.asNullable($convertertranslation);
  static JsonTypeConverter2<PolishStatus, String, String> $converterpolish =
      const EnumNameConverter<PolishStatus>(PolishStatus.values);
  static JsonTypeConverter2<PolishStatus?, String?, String?> $converterpolishn =
      JsonTypeConverter2.asNullable($converterpolish);
}

class MessageRow extends DataClass implements Insertable<MessageRow> {
  final String id;
  final String roomId;
  final String conversationKey;
  final String senderId;
  final String? senderNickname;
  final String? senderPet;
  final bool mine;
  final MessageKind kind;
  final String? phraseId;
  final String srcLang;
  final String body;
  final String? clientMsgId;
  final bool polishRequested;
  final int createdAt;

  /// The delivery columns are all null when there is none.
  final String? deliveryId;
  final String? targetLang;
  final String? baseText;
  final TranslationStatus? translation;
  final String? polishedText;
  final PolishStatus? polish;
  const MessageRow({
    required this.id,
    required this.roomId,
    required this.conversationKey,
    required this.senderId,
    this.senderNickname,
    this.senderPet,
    required this.mine,
    required this.kind,
    this.phraseId,
    required this.srcLang,
    required this.body,
    this.clientMsgId,
    required this.polishRequested,
    required this.createdAt,
    this.deliveryId,
    this.targetLang,
    this.baseText,
    this.translation,
    this.polishedText,
    this.polish,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['room_id'] = Variable<String>(roomId);
    map['conversation_key'] = Variable<String>(conversationKey);
    map['sender_id'] = Variable<String>(senderId);
    if (!nullToAbsent || senderNickname != null) {
      map['sender_nickname'] = Variable<String>(senderNickname);
    }
    if (!nullToAbsent || senderPet != null) {
      map['sender_pet'] = Variable<String>(senderPet);
    }
    map['mine'] = Variable<bool>(mine);
    {
      map['kind'] = Variable<String>($MessagesTable.$converterkind.toSql(kind));
    }
    if (!nullToAbsent || phraseId != null) {
      map['phrase_id'] = Variable<String>(phraseId);
    }
    map['src_lang'] = Variable<String>(srcLang);
    map['body'] = Variable<String>(body);
    if (!nullToAbsent || clientMsgId != null) {
      map['client_msg_id'] = Variable<String>(clientMsgId);
    }
    map['polish_requested'] = Variable<bool>(polishRequested);
    map['created_at'] = Variable<int>(createdAt);
    if (!nullToAbsent || deliveryId != null) {
      map['delivery_id'] = Variable<String>(deliveryId);
    }
    if (!nullToAbsent || targetLang != null) {
      map['target_lang'] = Variable<String>(targetLang);
    }
    if (!nullToAbsent || baseText != null) {
      map['base_text'] = Variable<String>(baseText);
    }
    if (!nullToAbsent || translation != null) {
      map['translation'] = Variable<String>(
        $MessagesTable.$convertertranslationn.toSql(translation),
      );
    }
    if (!nullToAbsent || polishedText != null) {
      map['polished_text'] = Variable<String>(polishedText);
    }
    if (!nullToAbsent || polish != null) {
      map['polish'] = Variable<String>(
        $MessagesTable.$converterpolishn.toSql(polish),
      );
    }
    return map;
  }

  MessagesCompanion toCompanion(bool nullToAbsent) {
    return MessagesCompanion(
      id: Value(id),
      roomId: Value(roomId),
      conversationKey: Value(conversationKey),
      senderId: Value(senderId),
      senderNickname: senderNickname == null && nullToAbsent
          ? const Value.absent()
          : Value(senderNickname),
      senderPet: senderPet == null && nullToAbsent
          ? const Value.absent()
          : Value(senderPet),
      mine: Value(mine),
      kind: Value(kind),
      phraseId: phraseId == null && nullToAbsent
          ? const Value.absent()
          : Value(phraseId),
      srcLang: Value(srcLang),
      body: Value(body),
      clientMsgId: clientMsgId == null && nullToAbsent
          ? const Value.absent()
          : Value(clientMsgId),
      polishRequested: Value(polishRequested),
      createdAt: Value(createdAt),
      deliveryId: deliveryId == null && nullToAbsent
          ? const Value.absent()
          : Value(deliveryId),
      targetLang: targetLang == null && nullToAbsent
          ? const Value.absent()
          : Value(targetLang),
      baseText: baseText == null && nullToAbsent
          ? const Value.absent()
          : Value(baseText),
      translation: translation == null && nullToAbsent
          ? const Value.absent()
          : Value(translation),
      polishedText: polishedText == null && nullToAbsent
          ? const Value.absent()
          : Value(polishedText),
      polish: polish == null && nullToAbsent
          ? const Value.absent()
          : Value(polish),
    );
  }

  factory MessageRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MessageRow(
      id: serializer.fromJson<String>(json['id']),
      roomId: serializer.fromJson<String>(json['roomId']),
      conversationKey: serializer.fromJson<String>(json['conversationKey']),
      senderId: serializer.fromJson<String>(json['senderId']),
      senderNickname: serializer.fromJson<String?>(json['senderNickname']),
      senderPet: serializer.fromJson<String?>(json['senderPet']),
      mine: serializer.fromJson<bool>(json['mine']),
      kind: $MessagesTable.$converterkind.fromJson(
        serializer.fromJson<String>(json['kind']),
      ),
      phraseId: serializer.fromJson<String?>(json['phraseId']),
      srcLang: serializer.fromJson<String>(json['srcLang']),
      body: serializer.fromJson<String>(json['body']),
      clientMsgId: serializer.fromJson<String?>(json['clientMsgId']),
      polishRequested: serializer.fromJson<bool>(json['polishRequested']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      deliveryId: serializer.fromJson<String?>(json['deliveryId']),
      targetLang: serializer.fromJson<String?>(json['targetLang']),
      baseText: serializer.fromJson<String?>(json['baseText']),
      translation: $MessagesTable.$convertertranslationn.fromJson(
        serializer.fromJson<String?>(json['translation']),
      ),
      polishedText: serializer.fromJson<String?>(json['polishedText']),
      polish: $MessagesTable.$converterpolishn.fromJson(
        serializer.fromJson<String?>(json['polish']),
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'roomId': serializer.toJson<String>(roomId),
      'conversationKey': serializer.toJson<String>(conversationKey),
      'senderId': serializer.toJson<String>(senderId),
      'senderNickname': serializer.toJson<String?>(senderNickname),
      'senderPet': serializer.toJson<String?>(senderPet),
      'mine': serializer.toJson<bool>(mine),
      'kind': serializer.toJson<String>(
        $MessagesTable.$converterkind.toJson(kind),
      ),
      'phraseId': serializer.toJson<String?>(phraseId),
      'srcLang': serializer.toJson<String>(srcLang),
      'body': serializer.toJson<String>(body),
      'clientMsgId': serializer.toJson<String?>(clientMsgId),
      'polishRequested': serializer.toJson<bool>(polishRequested),
      'createdAt': serializer.toJson<int>(createdAt),
      'deliveryId': serializer.toJson<String?>(deliveryId),
      'targetLang': serializer.toJson<String?>(targetLang),
      'baseText': serializer.toJson<String?>(baseText),
      'translation': serializer.toJson<String?>(
        $MessagesTable.$convertertranslationn.toJson(translation),
      ),
      'polishedText': serializer.toJson<String?>(polishedText),
      'polish': serializer.toJson<String?>(
        $MessagesTable.$converterpolishn.toJson(polish),
      ),
    };
  }

  MessageRow copyWith({
    String? id,
    String? roomId,
    String? conversationKey,
    String? senderId,
    Value<String?> senderNickname = const Value.absent(),
    Value<String?> senderPet = const Value.absent(),
    bool? mine,
    MessageKind? kind,
    Value<String?> phraseId = const Value.absent(),
    String? srcLang,
    String? body,
    Value<String?> clientMsgId = const Value.absent(),
    bool? polishRequested,
    int? createdAt,
    Value<String?> deliveryId = const Value.absent(),
    Value<String?> targetLang = const Value.absent(),
    Value<String?> baseText = const Value.absent(),
    Value<TranslationStatus?> translation = const Value.absent(),
    Value<String?> polishedText = const Value.absent(),
    Value<PolishStatus?> polish = const Value.absent(),
  }) => MessageRow(
    id: id ?? this.id,
    roomId: roomId ?? this.roomId,
    conversationKey: conversationKey ?? this.conversationKey,
    senderId: senderId ?? this.senderId,
    senderNickname: senderNickname.present
        ? senderNickname.value
        : this.senderNickname,
    senderPet: senderPet.present ? senderPet.value : this.senderPet,
    mine: mine ?? this.mine,
    kind: kind ?? this.kind,
    phraseId: phraseId.present ? phraseId.value : this.phraseId,
    srcLang: srcLang ?? this.srcLang,
    body: body ?? this.body,
    clientMsgId: clientMsgId.present ? clientMsgId.value : this.clientMsgId,
    polishRequested: polishRequested ?? this.polishRequested,
    createdAt: createdAt ?? this.createdAt,
    deliveryId: deliveryId.present ? deliveryId.value : this.deliveryId,
    targetLang: targetLang.present ? targetLang.value : this.targetLang,
    baseText: baseText.present ? baseText.value : this.baseText,
    translation: translation.present ? translation.value : this.translation,
    polishedText: polishedText.present ? polishedText.value : this.polishedText,
    polish: polish.present ? polish.value : this.polish,
  );
  MessageRow copyWithCompanion(MessagesCompanion data) {
    return MessageRow(
      id: data.id.present ? data.id.value : this.id,
      roomId: data.roomId.present ? data.roomId.value : this.roomId,
      conversationKey: data.conversationKey.present
          ? data.conversationKey.value
          : this.conversationKey,
      senderId: data.senderId.present ? data.senderId.value : this.senderId,
      senderNickname: data.senderNickname.present
          ? data.senderNickname.value
          : this.senderNickname,
      senderPet: data.senderPet.present ? data.senderPet.value : this.senderPet,
      mine: data.mine.present ? data.mine.value : this.mine,
      kind: data.kind.present ? data.kind.value : this.kind,
      phraseId: data.phraseId.present ? data.phraseId.value : this.phraseId,
      srcLang: data.srcLang.present ? data.srcLang.value : this.srcLang,
      body: data.body.present ? data.body.value : this.body,
      clientMsgId: data.clientMsgId.present
          ? data.clientMsgId.value
          : this.clientMsgId,
      polishRequested: data.polishRequested.present
          ? data.polishRequested.value
          : this.polishRequested,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      deliveryId: data.deliveryId.present
          ? data.deliveryId.value
          : this.deliveryId,
      targetLang: data.targetLang.present
          ? data.targetLang.value
          : this.targetLang,
      baseText: data.baseText.present ? data.baseText.value : this.baseText,
      translation: data.translation.present
          ? data.translation.value
          : this.translation,
      polishedText: data.polishedText.present
          ? data.polishedText.value
          : this.polishedText,
      polish: data.polish.present ? data.polish.value : this.polish,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MessageRow(')
          ..write('id: $id, ')
          ..write('roomId: $roomId, ')
          ..write('conversationKey: $conversationKey, ')
          ..write('senderId: $senderId, ')
          ..write('senderNickname: $senderNickname, ')
          ..write('senderPet: $senderPet, ')
          ..write('mine: $mine, ')
          ..write('kind: $kind, ')
          ..write('phraseId: $phraseId, ')
          ..write('srcLang: $srcLang, ')
          ..write('body: $body, ')
          ..write('clientMsgId: $clientMsgId, ')
          ..write('polishRequested: $polishRequested, ')
          ..write('createdAt: $createdAt, ')
          ..write('deliveryId: $deliveryId, ')
          ..write('targetLang: $targetLang, ')
          ..write('baseText: $baseText, ')
          ..write('translation: $translation, ')
          ..write('polishedText: $polishedText, ')
          ..write('polish: $polish')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    roomId,
    conversationKey,
    senderId,
    senderNickname,
    senderPet,
    mine,
    kind,
    phraseId,
    srcLang,
    body,
    clientMsgId,
    polishRequested,
    createdAt,
    deliveryId,
    targetLang,
    baseText,
    translation,
    polishedText,
    polish,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MessageRow &&
          other.id == this.id &&
          other.roomId == this.roomId &&
          other.conversationKey == this.conversationKey &&
          other.senderId == this.senderId &&
          other.senderNickname == this.senderNickname &&
          other.senderPet == this.senderPet &&
          other.mine == this.mine &&
          other.kind == this.kind &&
          other.phraseId == this.phraseId &&
          other.srcLang == this.srcLang &&
          other.body == this.body &&
          other.clientMsgId == this.clientMsgId &&
          other.polishRequested == this.polishRequested &&
          other.createdAt == this.createdAt &&
          other.deliveryId == this.deliveryId &&
          other.targetLang == this.targetLang &&
          other.baseText == this.baseText &&
          other.translation == this.translation &&
          other.polishedText == this.polishedText &&
          other.polish == this.polish);
}

class MessagesCompanion extends UpdateCompanion<MessageRow> {
  final Value<String> id;
  final Value<String> roomId;
  final Value<String> conversationKey;
  final Value<String> senderId;
  final Value<String?> senderNickname;
  final Value<String?> senderPet;
  final Value<bool> mine;
  final Value<MessageKind> kind;
  final Value<String?> phraseId;
  final Value<String> srcLang;
  final Value<String> body;
  final Value<String?> clientMsgId;
  final Value<bool> polishRequested;
  final Value<int> createdAt;
  final Value<String?> deliveryId;
  final Value<String?> targetLang;
  final Value<String?> baseText;
  final Value<TranslationStatus?> translation;
  final Value<String?> polishedText;
  final Value<PolishStatus?> polish;
  final Value<int> rowid;
  const MessagesCompanion({
    this.id = const Value.absent(),
    this.roomId = const Value.absent(),
    this.conversationKey = const Value.absent(),
    this.senderId = const Value.absent(),
    this.senderNickname = const Value.absent(),
    this.senderPet = const Value.absent(),
    this.mine = const Value.absent(),
    this.kind = const Value.absent(),
    this.phraseId = const Value.absent(),
    this.srcLang = const Value.absent(),
    this.body = const Value.absent(),
    this.clientMsgId = const Value.absent(),
    this.polishRequested = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.deliveryId = const Value.absent(),
    this.targetLang = const Value.absent(),
    this.baseText = const Value.absent(),
    this.translation = const Value.absent(),
    this.polishedText = const Value.absent(),
    this.polish = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MessagesCompanion.insert({
    required String id,
    required String roomId,
    required String conversationKey,
    required String senderId,
    this.senderNickname = const Value.absent(),
    this.senderPet = const Value.absent(),
    required bool mine,
    required MessageKind kind,
    this.phraseId = const Value.absent(),
    required String srcLang,
    required String body,
    this.clientMsgId = const Value.absent(),
    required bool polishRequested,
    required int createdAt,
    this.deliveryId = const Value.absent(),
    this.targetLang = const Value.absent(),
    this.baseText = const Value.absent(),
    this.translation = const Value.absent(),
    this.polishedText = const Value.absent(),
    this.polish = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       roomId = Value(roomId),
       conversationKey = Value(conversationKey),
       senderId = Value(senderId),
       mine = Value(mine),
       kind = Value(kind),
       srcLang = Value(srcLang),
       body = Value(body),
       polishRequested = Value(polishRequested),
       createdAt = Value(createdAt);
  static Insertable<MessageRow> custom({
    Expression<String>? id,
    Expression<String>? roomId,
    Expression<String>? conversationKey,
    Expression<String>? senderId,
    Expression<String>? senderNickname,
    Expression<String>? senderPet,
    Expression<bool>? mine,
    Expression<String>? kind,
    Expression<String>? phraseId,
    Expression<String>? srcLang,
    Expression<String>? body,
    Expression<String>? clientMsgId,
    Expression<bool>? polishRequested,
    Expression<int>? createdAt,
    Expression<String>? deliveryId,
    Expression<String>? targetLang,
    Expression<String>? baseText,
    Expression<String>? translation,
    Expression<String>? polishedText,
    Expression<String>? polish,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (roomId != null) 'room_id': roomId,
      if (conversationKey != null) 'conversation_key': conversationKey,
      if (senderId != null) 'sender_id': senderId,
      if (senderNickname != null) 'sender_nickname': senderNickname,
      if (senderPet != null) 'sender_pet': senderPet,
      if (mine != null) 'mine': mine,
      if (kind != null) 'kind': kind,
      if (phraseId != null) 'phrase_id': phraseId,
      if (srcLang != null) 'src_lang': srcLang,
      if (body != null) 'body': body,
      if (clientMsgId != null) 'client_msg_id': clientMsgId,
      if (polishRequested != null) 'polish_requested': polishRequested,
      if (createdAt != null) 'created_at': createdAt,
      if (deliveryId != null) 'delivery_id': deliveryId,
      if (targetLang != null) 'target_lang': targetLang,
      if (baseText != null) 'base_text': baseText,
      if (translation != null) 'translation': translation,
      if (polishedText != null) 'polished_text': polishedText,
      if (polish != null) 'polish': polish,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MessagesCompanion copyWith({
    Value<String>? id,
    Value<String>? roomId,
    Value<String>? conversationKey,
    Value<String>? senderId,
    Value<String?>? senderNickname,
    Value<String?>? senderPet,
    Value<bool>? mine,
    Value<MessageKind>? kind,
    Value<String?>? phraseId,
    Value<String>? srcLang,
    Value<String>? body,
    Value<String?>? clientMsgId,
    Value<bool>? polishRequested,
    Value<int>? createdAt,
    Value<String?>? deliveryId,
    Value<String?>? targetLang,
    Value<String?>? baseText,
    Value<TranslationStatus?>? translation,
    Value<String?>? polishedText,
    Value<PolishStatus?>? polish,
    Value<int>? rowid,
  }) {
    return MessagesCompanion(
      id: id ?? this.id,
      roomId: roomId ?? this.roomId,
      conversationKey: conversationKey ?? this.conversationKey,
      senderId: senderId ?? this.senderId,
      senderNickname: senderNickname ?? this.senderNickname,
      senderPet: senderPet ?? this.senderPet,
      mine: mine ?? this.mine,
      kind: kind ?? this.kind,
      phraseId: phraseId ?? this.phraseId,
      srcLang: srcLang ?? this.srcLang,
      body: body ?? this.body,
      clientMsgId: clientMsgId ?? this.clientMsgId,
      polishRequested: polishRequested ?? this.polishRequested,
      createdAt: createdAt ?? this.createdAt,
      deliveryId: deliveryId ?? this.deliveryId,
      targetLang: targetLang ?? this.targetLang,
      baseText: baseText ?? this.baseText,
      translation: translation ?? this.translation,
      polishedText: polishedText ?? this.polishedText,
      polish: polish ?? this.polish,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (roomId.present) {
      map['room_id'] = Variable<String>(roomId.value);
    }
    if (conversationKey.present) {
      map['conversation_key'] = Variable<String>(conversationKey.value);
    }
    if (senderId.present) {
      map['sender_id'] = Variable<String>(senderId.value);
    }
    if (senderNickname.present) {
      map['sender_nickname'] = Variable<String>(senderNickname.value);
    }
    if (senderPet.present) {
      map['sender_pet'] = Variable<String>(senderPet.value);
    }
    if (mine.present) {
      map['mine'] = Variable<bool>(mine.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(
        $MessagesTable.$converterkind.toSql(kind.value),
      );
    }
    if (phraseId.present) {
      map['phrase_id'] = Variable<String>(phraseId.value);
    }
    if (srcLang.present) {
      map['src_lang'] = Variable<String>(srcLang.value);
    }
    if (body.present) {
      map['body'] = Variable<String>(body.value);
    }
    if (clientMsgId.present) {
      map['client_msg_id'] = Variable<String>(clientMsgId.value);
    }
    if (polishRequested.present) {
      map['polish_requested'] = Variable<bool>(polishRequested.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (deliveryId.present) {
      map['delivery_id'] = Variable<String>(deliveryId.value);
    }
    if (targetLang.present) {
      map['target_lang'] = Variable<String>(targetLang.value);
    }
    if (baseText.present) {
      map['base_text'] = Variable<String>(baseText.value);
    }
    if (translation.present) {
      map['translation'] = Variable<String>(
        $MessagesTable.$convertertranslationn.toSql(translation.value),
      );
    }
    if (polishedText.present) {
      map['polished_text'] = Variable<String>(polishedText.value);
    }
    if (polish.present) {
      map['polish'] = Variable<String>(
        $MessagesTable.$converterpolishn.toSql(polish.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MessagesCompanion(')
          ..write('id: $id, ')
          ..write('roomId: $roomId, ')
          ..write('conversationKey: $conversationKey, ')
          ..write('senderId: $senderId, ')
          ..write('senderNickname: $senderNickname, ')
          ..write('senderPet: $senderPet, ')
          ..write('mine: $mine, ')
          ..write('kind: $kind, ')
          ..write('phraseId: $phraseId, ')
          ..write('srcLang: $srcLang, ')
          ..write('body: $body, ')
          ..write('clientMsgId: $clientMsgId, ')
          ..write('polishRequested: $polishRequested, ')
          ..write('createdAt: $createdAt, ')
          ..write('deliveryId: $deliveryId, ')
          ..write('targetLang: $targetLang, ')
          ..write('baseText: $baseText, ')
          ..write('translation: $translation, ')
          ..write('polishedText: $polishedText, ')
          ..write('polish: $polish, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $OutboxTable extends Outbox with TableInfo<$OutboxTable, OutboxRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OutboxTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _clientMsgIdMeta = const VerificationMeta(
    'clientMsgId',
  );
  @override
  late final GeneratedColumn<String> clientMsgId = GeneratedColumn<String>(
    'client_msg_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _roomIdMeta = const VerificationMeta('roomId');
  @override
  late final GeneratedColumn<String> roomId = GeneratedColumn<String>(
    'room_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _conversationKeyMeta = const VerificationMeta(
    'conversationKey',
  );
  @override
  late final GeneratedColumn<String> conversationKey = GeneratedColumn<String>(
    'conversation_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<MessageKind, String> kind =
      GeneratedColumn<String>(
        'kind',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<MessageKind>($OutboxTable.$converterkind);
  static const VerificationMeta _bodyMeta = const VerificationMeta('body');
  @override
  late final GeneratedColumn<String> body = GeneratedColumn<String>(
    'body',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _phraseIdMeta = const VerificationMeta(
    'phraseId',
  );
  @override
  late final GeneratedColumn<String> phraseId = GeneratedColumn<String>(
    'phrase_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _polishMeta = const VerificationMeta('polish');
  @override
  late final GeneratedColumn<bool> polish = GeneratedColumn<bool>(
    'polish',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("polish" IN (0, 1))',
    ),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<OutboxState, String> state =
      GeneratedColumn<String>(
        'state',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<OutboxState>($OutboxTable.$converterstate);
  static const VerificationMeta _attemptsMeta = const VerificationMeta(
    'attempts',
  );
  @override
  late final GeneratedColumn<int> attempts = GeneratedColumn<int>(
    'attempts',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _errorCodeMeta = const VerificationMeta(
    'errorCode',
  );
  @override
  late final GeneratedColumn<String> errorCode = GeneratedColumn<String>(
    'error_code',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _errorReasonMeta = const VerificationMeta(
    'errorReason',
  );
  @override
  late final GeneratedColumn<String> errorReason = GeneratedColumn<String>(
    'error_reason',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    clientMsgId,
    roomId,
    conversationKey,
    kind,
    body,
    phraseId,
    polish,
    createdAt,
    state,
    attempts,
    errorCode,
    errorReason,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'outbox';
  @override
  VerificationContext validateIntegrity(
    Insertable<OutboxRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('client_msg_id')) {
      context.handle(
        _clientMsgIdMeta,
        clientMsgId.isAcceptableOrUnknown(
          data['client_msg_id']!,
          _clientMsgIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_clientMsgIdMeta);
    }
    if (data.containsKey('room_id')) {
      context.handle(
        _roomIdMeta,
        roomId.isAcceptableOrUnknown(data['room_id']!, _roomIdMeta),
      );
    } else if (isInserting) {
      context.missing(_roomIdMeta);
    }
    if (data.containsKey('conversation_key')) {
      context.handle(
        _conversationKeyMeta,
        conversationKey.isAcceptableOrUnknown(
          data['conversation_key']!,
          _conversationKeyMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_conversationKeyMeta);
    }
    if (data.containsKey('body')) {
      context.handle(
        _bodyMeta,
        body.isAcceptableOrUnknown(data['body']!, _bodyMeta),
      );
    }
    if (data.containsKey('phrase_id')) {
      context.handle(
        _phraseIdMeta,
        phraseId.isAcceptableOrUnknown(data['phrase_id']!, _phraseIdMeta),
      );
    }
    if (data.containsKey('polish')) {
      context.handle(
        _polishMeta,
        polish.isAcceptableOrUnknown(data['polish']!, _polishMeta),
      );
    } else if (isInserting) {
      context.missing(_polishMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('attempts')) {
      context.handle(
        _attemptsMeta,
        attempts.isAcceptableOrUnknown(data['attempts']!, _attemptsMeta),
      );
    } else if (isInserting) {
      context.missing(_attemptsMeta);
    }
    if (data.containsKey('error_code')) {
      context.handle(
        _errorCodeMeta,
        errorCode.isAcceptableOrUnknown(data['error_code']!, _errorCodeMeta),
      );
    }
    if (data.containsKey('error_reason')) {
      context.handle(
        _errorReasonMeta,
        errorReason.isAcceptableOrUnknown(
          data['error_reason']!,
          _errorReasonMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {clientMsgId};
  @override
  OutboxRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OutboxRow(
      clientMsgId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}client_msg_id'],
      )!,
      roomId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}room_id'],
      )!,
      conversationKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}conversation_key'],
      )!,
      kind: $OutboxTable.$converterkind.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}kind'],
        )!,
      ),
      body: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}body'],
      ),
      phraseId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}phrase_id'],
      ),
      polish: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}polish'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      state: $OutboxTable.$converterstate.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}state'],
        )!,
      ),
      attempts: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}attempts'],
      )!,
      errorCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}error_code'],
      ),
      errorReason: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}error_reason'],
      ),
    );
  }

  @override
  $OutboxTable createAlias(String alias) {
    return $OutboxTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<MessageKind, String, String> $converterkind =
      const EnumNameConverter<MessageKind>(MessageKind.values);
  static JsonTypeConverter2<OutboxState, String, String> $converterstate =
      const EnumNameConverter<OutboxState>(OutboxState.values);
}

class OutboxRow extends DataClass implements Insertable<OutboxRow> {
  final String clientMsgId;
  final String roomId;
  final String conversationKey;
  final MessageKind kind;
  final String? body;
  final String? phraseId;
  final bool polish;
  final int createdAt;
  final OutboxState state;
  final int attempts;
  final String? errorCode;
  final String? errorReason;
  const OutboxRow({
    required this.clientMsgId,
    required this.roomId,
    required this.conversationKey,
    required this.kind,
    this.body,
    this.phraseId,
    required this.polish,
    required this.createdAt,
    required this.state,
    required this.attempts,
    this.errorCode,
    this.errorReason,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['client_msg_id'] = Variable<String>(clientMsgId);
    map['room_id'] = Variable<String>(roomId);
    map['conversation_key'] = Variable<String>(conversationKey);
    {
      map['kind'] = Variable<String>($OutboxTable.$converterkind.toSql(kind));
    }
    if (!nullToAbsent || body != null) {
      map['body'] = Variable<String>(body);
    }
    if (!nullToAbsent || phraseId != null) {
      map['phrase_id'] = Variable<String>(phraseId);
    }
    map['polish'] = Variable<bool>(polish);
    map['created_at'] = Variable<int>(createdAt);
    {
      map['state'] = Variable<String>(
        $OutboxTable.$converterstate.toSql(state),
      );
    }
    map['attempts'] = Variable<int>(attempts);
    if (!nullToAbsent || errorCode != null) {
      map['error_code'] = Variable<String>(errorCode);
    }
    if (!nullToAbsent || errorReason != null) {
      map['error_reason'] = Variable<String>(errorReason);
    }
    return map;
  }

  OutboxCompanion toCompanion(bool nullToAbsent) {
    return OutboxCompanion(
      clientMsgId: Value(clientMsgId),
      roomId: Value(roomId),
      conversationKey: Value(conversationKey),
      kind: Value(kind),
      body: body == null && nullToAbsent ? const Value.absent() : Value(body),
      phraseId: phraseId == null && nullToAbsent
          ? const Value.absent()
          : Value(phraseId),
      polish: Value(polish),
      createdAt: Value(createdAt),
      state: Value(state),
      attempts: Value(attempts),
      errorCode: errorCode == null && nullToAbsent
          ? const Value.absent()
          : Value(errorCode),
      errorReason: errorReason == null && nullToAbsent
          ? const Value.absent()
          : Value(errorReason),
    );
  }

  factory OutboxRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OutboxRow(
      clientMsgId: serializer.fromJson<String>(json['clientMsgId']),
      roomId: serializer.fromJson<String>(json['roomId']),
      conversationKey: serializer.fromJson<String>(json['conversationKey']),
      kind: $OutboxTable.$converterkind.fromJson(
        serializer.fromJson<String>(json['kind']),
      ),
      body: serializer.fromJson<String?>(json['body']),
      phraseId: serializer.fromJson<String?>(json['phraseId']),
      polish: serializer.fromJson<bool>(json['polish']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      state: $OutboxTable.$converterstate.fromJson(
        serializer.fromJson<String>(json['state']),
      ),
      attempts: serializer.fromJson<int>(json['attempts']),
      errorCode: serializer.fromJson<String?>(json['errorCode']),
      errorReason: serializer.fromJson<String?>(json['errorReason']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'clientMsgId': serializer.toJson<String>(clientMsgId),
      'roomId': serializer.toJson<String>(roomId),
      'conversationKey': serializer.toJson<String>(conversationKey),
      'kind': serializer.toJson<String>(
        $OutboxTable.$converterkind.toJson(kind),
      ),
      'body': serializer.toJson<String?>(body),
      'phraseId': serializer.toJson<String?>(phraseId),
      'polish': serializer.toJson<bool>(polish),
      'createdAt': serializer.toJson<int>(createdAt),
      'state': serializer.toJson<String>(
        $OutboxTable.$converterstate.toJson(state),
      ),
      'attempts': serializer.toJson<int>(attempts),
      'errorCode': serializer.toJson<String?>(errorCode),
      'errorReason': serializer.toJson<String?>(errorReason),
    };
  }

  OutboxRow copyWith({
    String? clientMsgId,
    String? roomId,
    String? conversationKey,
    MessageKind? kind,
    Value<String?> body = const Value.absent(),
    Value<String?> phraseId = const Value.absent(),
    bool? polish,
    int? createdAt,
    OutboxState? state,
    int? attempts,
    Value<String?> errorCode = const Value.absent(),
    Value<String?> errorReason = const Value.absent(),
  }) => OutboxRow(
    clientMsgId: clientMsgId ?? this.clientMsgId,
    roomId: roomId ?? this.roomId,
    conversationKey: conversationKey ?? this.conversationKey,
    kind: kind ?? this.kind,
    body: body.present ? body.value : this.body,
    phraseId: phraseId.present ? phraseId.value : this.phraseId,
    polish: polish ?? this.polish,
    createdAt: createdAt ?? this.createdAt,
    state: state ?? this.state,
    attempts: attempts ?? this.attempts,
    errorCode: errorCode.present ? errorCode.value : this.errorCode,
    errorReason: errorReason.present ? errorReason.value : this.errorReason,
  );
  OutboxRow copyWithCompanion(OutboxCompanion data) {
    return OutboxRow(
      clientMsgId: data.clientMsgId.present
          ? data.clientMsgId.value
          : this.clientMsgId,
      roomId: data.roomId.present ? data.roomId.value : this.roomId,
      conversationKey: data.conversationKey.present
          ? data.conversationKey.value
          : this.conversationKey,
      kind: data.kind.present ? data.kind.value : this.kind,
      body: data.body.present ? data.body.value : this.body,
      phraseId: data.phraseId.present ? data.phraseId.value : this.phraseId,
      polish: data.polish.present ? data.polish.value : this.polish,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      state: data.state.present ? data.state.value : this.state,
      attempts: data.attempts.present ? data.attempts.value : this.attempts,
      errorCode: data.errorCode.present ? data.errorCode.value : this.errorCode,
      errorReason: data.errorReason.present
          ? data.errorReason.value
          : this.errorReason,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OutboxRow(')
          ..write('clientMsgId: $clientMsgId, ')
          ..write('roomId: $roomId, ')
          ..write('conversationKey: $conversationKey, ')
          ..write('kind: $kind, ')
          ..write('body: $body, ')
          ..write('phraseId: $phraseId, ')
          ..write('polish: $polish, ')
          ..write('createdAt: $createdAt, ')
          ..write('state: $state, ')
          ..write('attempts: $attempts, ')
          ..write('errorCode: $errorCode, ')
          ..write('errorReason: $errorReason')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    clientMsgId,
    roomId,
    conversationKey,
    kind,
    body,
    phraseId,
    polish,
    createdAt,
    state,
    attempts,
    errorCode,
    errorReason,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OutboxRow &&
          other.clientMsgId == this.clientMsgId &&
          other.roomId == this.roomId &&
          other.conversationKey == this.conversationKey &&
          other.kind == this.kind &&
          other.body == this.body &&
          other.phraseId == this.phraseId &&
          other.polish == this.polish &&
          other.createdAt == this.createdAt &&
          other.state == this.state &&
          other.attempts == this.attempts &&
          other.errorCode == this.errorCode &&
          other.errorReason == this.errorReason);
}

class OutboxCompanion extends UpdateCompanion<OutboxRow> {
  final Value<String> clientMsgId;
  final Value<String> roomId;
  final Value<String> conversationKey;
  final Value<MessageKind> kind;
  final Value<String?> body;
  final Value<String?> phraseId;
  final Value<bool> polish;
  final Value<int> createdAt;
  final Value<OutboxState> state;
  final Value<int> attempts;
  final Value<String?> errorCode;
  final Value<String?> errorReason;
  final Value<int> rowid;
  const OutboxCompanion({
    this.clientMsgId = const Value.absent(),
    this.roomId = const Value.absent(),
    this.conversationKey = const Value.absent(),
    this.kind = const Value.absent(),
    this.body = const Value.absent(),
    this.phraseId = const Value.absent(),
    this.polish = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.state = const Value.absent(),
    this.attempts = const Value.absent(),
    this.errorCode = const Value.absent(),
    this.errorReason = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  OutboxCompanion.insert({
    required String clientMsgId,
    required String roomId,
    required String conversationKey,
    required MessageKind kind,
    this.body = const Value.absent(),
    this.phraseId = const Value.absent(),
    required bool polish,
    required int createdAt,
    required OutboxState state,
    required int attempts,
    this.errorCode = const Value.absent(),
    this.errorReason = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : clientMsgId = Value(clientMsgId),
       roomId = Value(roomId),
       conversationKey = Value(conversationKey),
       kind = Value(kind),
       polish = Value(polish),
       createdAt = Value(createdAt),
       state = Value(state),
       attempts = Value(attempts);
  static Insertable<OutboxRow> custom({
    Expression<String>? clientMsgId,
    Expression<String>? roomId,
    Expression<String>? conversationKey,
    Expression<String>? kind,
    Expression<String>? body,
    Expression<String>? phraseId,
    Expression<bool>? polish,
    Expression<int>? createdAt,
    Expression<String>? state,
    Expression<int>? attempts,
    Expression<String>? errorCode,
    Expression<String>? errorReason,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (clientMsgId != null) 'client_msg_id': clientMsgId,
      if (roomId != null) 'room_id': roomId,
      if (conversationKey != null) 'conversation_key': conversationKey,
      if (kind != null) 'kind': kind,
      if (body != null) 'body': body,
      if (phraseId != null) 'phrase_id': phraseId,
      if (polish != null) 'polish': polish,
      if (createdAt != null) 'created_at': createdAt,
      if (state != null) 'state': state,
      if (attempts != null) 'attempts': attempts,
      if (errorCode != null) 'error_code': errorCode,
      if (errorReason != null) 'error_reason': errorReason,
      if (rowid != null) 'rowid': rowid,
    });
  }

  OutboxCompanion copyWith({
    Value<String>? clientMsgId,
    Value<String>? roomId,
    Value<String>? conversationKey,
    Value<MessageKind>? kind,
    Value<String?>? body,
    Value<String?>? phraseId,
    Value<bool>? polish,
    Value<int>? createdAt,
    Value<OutboxState>? state,
    Value<int>? attempts,
    Value<String?>? errorCode,
    Value<String?>? errorReason,
    Value<int>? rowid,
  }) {
    return OutboxCompanion(
      clientMsgId: clientMsgId ?? this.clientMsgId,
      roomId: roomId ?? this.roomId,
      conversationKey: conversationKey ?? this.conversationKey,
      kind: kind ?? this.kind,
      body: body ?? this.body,
      phraseId: phraseId ?? this.phraseId,
      polish: polish ?? this.polish,
      createdAt: createdAt ?? this.createdAt,
      state: state ?? this.state,
      attempts: attempts ?? this.attempts,
      errorCode: errorCode ?? this.errorCode,
      errorReason: errorReason ?? this.errorReason,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (clientMsgId.present) {
      map['client_msg_id'] = Variable<String>(clientMsgId.value);
    }
    if (roomId.present) {
      map['room_id'] = Variable<String>(roomId.value);
    }
    if (conversationKey.present) {
      map['conversation_key'] = Variable<String>(conversationKey.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(
        $OutboxTable.$converterkind.toSql(kind.value),
      );
    }
    if (body.present) {
      map['body'] = Variable<String>(body.value);
    }
    if (phraseId.present) {
      map['phrase_id'] = Variable<String>(phraseId.value);
    }
    if (polish.present) {
      map['polish'] = Variable<bool>(polish.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (state.present) {
      map['state'] = Variable<String>(
        $OutboxTable.$converterstate.toSql(state.value),
      );
    }
    if (attempts.present) {
      map['attempts'] = Variable<int>(attempts.value);
    }
    if (errorCode.present) {
      map['error_code'] = Variable<String>(errorCode.value);
    }
    if (errorReason.present) {
      map['error_reason'] = Variable<String>(errorReason.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OutboxCompanion(')
          ..write('clientMsgId: $clientMsgId, ')
          ..write('roomId: $roomId, ')
          ..write('conversationKey: $conversationKey, ')
          ..write('kind: $kind, ')
          ..write('body: $body, ')
          ..write('phraseId: $phraseId, ')
          ..write('polish: $polish, ')
          ..write('createdAt: $createdAt, ')
          ..write('state: $state, ')
          ..write('attempts: $attempts, ')
          ..write('errorCode: $errorCode, ')
          ..write('errorReason: $errorReason, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RoomSyncsTable extends RoomSyncs
    with TableInfo<$RoomSyncsTable, RoomSyncRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RoomSyncsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _roomIdMeta = const VerificationMeta('roomId');
  @override
  late final GeneratedColumn<String> roomId = GeneratedColumn<String>(
    'room_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _syncedMeta = const VerificationMeta('synced');
  @override
  late final GeneratedColumn<bool> synced = GeneratedColumn<bool>(
    'synced',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("synced" IN (0, 1))',
    ),
  );
  static const VerificationMeta _cursorMeta = const VerificationMeta('cursor');
  @override
  late final GeneratedColumn<String> cursor = GeneratedColumn<String>(
    'cursor',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _baselineMeta = const VerificationMeta(
    'baseline',
  );
  @override
  late final GeneratedColumn<String> baseline = GeneratedColumn<String>(
    'baseline',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [roomId, synced, cursor, baseline];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'room_sync';
  @override
  VerificationContext validateIntegrity(
    Insertable<RoomSyncRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('room_id')) {
      context.handle(
        _roomIdMeta,
        roomId.isAcceptableOrUnknown(data['room_id']!, _roomIdMeta),
      );
    } else if (isInserting) {
      context.missing(_roomIdMeta);
    }
    if (data.containsKey('synced')) {
      context.handle(
        _syncedMeta,
        synced.isAcceptableOrUnknown(data['synced']!, _syncedMeta),
      );
    } else if (isInserting) {
      context.missing(_syncedMeta);
    }
    if (data.containsKey('cursor')) {
      context.handle(
        _cursorMeta,
        cursor.isAcceptableOrUnknown(data['cursor']!, _cursorMeta),
      );
    }
    if (data.containsKey('baseline')) {
      context.handle(
        _baselineMeta,
        baseline.isAcceptableOrUnknown(data['baseline']!, _baselineMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {roomId};
  @override
  RoomSyncRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RoomSyncRow(
      roomId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}room_id'],
      )!,
      synced: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}synced'],
      )!,
      cursor: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cursor'],
      ),
      baseline: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}baseline'],
      ),
    );
  }

  @override
  $RoomSyncsTable createAlias(String alias) {
    return $RoomSyncsTable(attachedDatabase, alias);
  }
}

class RoomSyncRow extends DataClass implements Insertable<RoomSyncRow> {
  final String roomId;
  final bool synced;
  final String? cursor;
  final String? baseline;
  const RoomSyncRow({
    required this.roomId,
    required this.synced,
    this.cursor,
    this.baseline,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['room_id'] = Variable<String>(roomId);
    map['synced'] = Variable<bool>(synced);
    if (!nullToAbsent || cursor != null) {
      map['cursor'] = Variable<String>(cursor);
    }
    if (!nullToAbsent || baseline != null) {
      map['baseline'] = Variable<String>(baseline);
    }
    return map;
  }

  RoomSyncsCompanion toCompanion(bool nullToAbsent) {
    return RoomSyncsCompanion(
      roomId: Value(roomId),
      synced: Value(synced),
      cursor: cursor == null && nullToAbsent
          ? const Value.absent()
          : Value(cursor),
      baseline: baseline == null && nullToAbsent
          ? const Value.absent()
          : Value(baseline),
    );
  }

  factory RoomSyncRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RoomSyncRow(
      roomId: serializer.fromJson<String>(json['roomId']),
      synced: serializer.fromJson<bool>(json['synced']),
      cursor: serializer.fromJson<String?>(json['cursor']),
      baseline: serializer.fromJson<String?>(json['baseline']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'roomId': serializer.toJson<String>(roomId),
      'synced': serializer.toJson<bool>(synced),
      'cursor': serializer.toJson<String?>(cursor),
      'baseline': serializer.toJson<String?>(baseline),
    };
  }

  RoomSyncRow copyWith({
    String? roomId,
    bool? synced,
    Value<String?> cursor = const Value.absent(),
    Value<String?> baseline = const Value.absent(),
  }) => RoomSyncRow(
    roomId: roomId ?? this.roomId,
    synced: synced ?? this.synced,
    cursor: cursor.present ? cursor.value : this.cursor,
    baseline: baseline.present ? baseline.value : this.baseline,
  );
  RoomSyncRow copyWithCompanion(RoomSyncsCompanion data) {
    return RoomSyncRow(
      roomId: data.roomId.present ? data.roomId.value : this.roomId,
      synced: data.synced.present ? data.synced.value : this.synced,
      cursor: data.cursor.present ? data.cursor.value : this.cursor,
      baseline: data.baseline.present ? data.baseline.value : this.baseline,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RoomSyncRow(')
          ..write('roomId: $roomId, ')
          ..write('synced: $synced, ')
          ..write('cursor: $cursor, ')
          ..write('baseline: $baseline')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(roomId, synced, cursor, baseline);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RoomSyncRow &&
          other.roomId == this.roomId &&
          other.synced == this.synced &&
          other.cursor == this.cursor &&
          other.baseline == this.baseline);
}

class RoomSyncsCompanion extends UpdateCompanion<RoomSyncRow> {
  final Value<String> roomId;
  final Value<bool> synced;
  final Value<String?> cursor;
  final Value<String?> baseline;
  final Value<int> rowid;
  const RoomSyncsCompanion({
    this.roomId = const Value.absent(),
    this.synced = const Value.absent(),
    this.cursor = const Value.absent(),
    this.baseline = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RoomSyncsCompanion.insert({
    required String roomId,
    required bool synced,
    this.cursor = const Value.absent(),
    this.baseline = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : roomId = Value(roomId),
       synced = Value(synced);
  static Insertable<RoomSyncRow> custom({
    Expression<String>? roomId,
    Expression<bool>? synced,
    Expression<String>? cursor,
    Expression<String>? baseline,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (roomId != null) 'room_id': roomId,
      if (synced != null) 'synced': synced,
      if (cursor != null) 'cursor': cursor,
      if (baseline != null) 'baseline': baseline,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RoomSyncsCompanion copyWith({
    Value<String>? roomId,
    Value<bool>? synced,
    Value<String?>? cursor,
    Value<String?>? baseline,
    Value<int>? rowid,
  }) {
    return RoomSyncsCompanion(
      roomId: roomId ?? this.roomId,
      synced: synced ?? this.synced,
      cursor: cursor ?? this.cursor,
      baseline: baseline ?? this.baseline,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (roomId.present) {
      map['room_id'] = Variable<String>(roomId.value);
    }
    if (synced.present) {
      map['synced'] = Variable<bool>(synced.value);
    }
    if (cursor.present) {
      map['cursor'] = Variable<String>(cursor.value);
    }
    if (baseline.present) {
      map['baseline'] = Variable<String>(baseline.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RoomSyncsCompanion(')
          ..write('roomId: $roomId, ')
          ..write('synced: $synced, ')
          ..write('cursor: $cursor, ')
          ..write('baseline: $baseline, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ConversationsTable extends Conversations
    with TableInfo<$ConversationsTable, ConversationStateRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ConversationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _roomIdMeta = const VerificationMeta('roomId');
  @override
  late final GeneratedColumn<String> roomId = GeneratedColumn<String>(
    'room_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _conversationKeyMeta = const VerificationMeta(
    'conversationKey',
  );
  @override
  late final GeneratedColumn<String> conversationKey = GeneratedColumn<String>(
    'conversation_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lastReadIdMeta = const VerificationMeta(
    'lastReadId',
  );
  @override
  late final GeneratedColumn<String> lastReadId = GeneratedColumn<String>(
    'last_read_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _reachedStartMeta = const VerificationMeta(
    'reachedStart',
  );
  @override
  late final GeneratedColumn<bool> reachedStart = GeneratedColumn<bool>(
    'reached_start',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("reached_start" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    roomId,
    conversationKey,
    lastReadId,
    reachedStart,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'conversations';
  @override
  VerificationContext validateIntegrity(
    Insertable<ConversationStateRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('room_id')) {
      context.handle(
        _roomIdMeta,
        roomId.isAcceptableOrUnknown(data['room_id']!, _roomIdMeta),
      );
    } else if (isInserting) {
      context.missing(_roomIdMeta);
    }
    if (data.containsKey('conversation_key')) {
      context.handle(
        _conversationKeyMeta,
        conversationKey.isAcceptableOrUnknown(
          data['conversation_key']!,
          _conversationKeyMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_conversationKeyMeta);
    }
    if (data.containsKey('last_read_id')) {
      context.handle(
        _lastReadIdMeta,
        lastReadId.isAcceptableOrUnknown(
          data['last_read_id']!,
          _lastReadIdMeta,
        ),
      );
    }
    if (data.containsKey('reached_start')) {
      context.handle(
        _reachedStartMeta,
        reachedStart.isAcceptableOrUnknown(
          data['reached_start']!,
          _reachedStartMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {roomId, conversationKey};
  @override
  ConversationStateRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ConversationStateRow(
      roomId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}room_id'],
      )!,
      conversationKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}conversation_key'],
      )!,
      lastReadId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_read_id'],
      ),
      reachedStart: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}reached_start'],
      )!,
    );
  }

  @override
  $ConversationsTable createAlias(String alias) {
    return $ConversationsTable(attachedDatabase, alias);
  }
}

class ConversationStateRow extends DataClass
    implements Insertable<ConversationStateRow> {
  final String roomId;
  final String conversationKey;
  final String? lastReadId;
  final bool reachedStart;
  const ConversationStateRow({
    required this.roomId,
    required this.conversationKey,
    this.lastReadId,
    required this.reachedStart,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['room_id'] = Variable<String>(roomId);
    map['conversation_key'] = Variable<String>(conversationKey);
    if (!nullToAbsent || lastReadId != null) {
      map['last_read_id'] = Variable<String>(lastReadId);
    }
    map['reached_start'] = Variable<bool>(reachedStart);
    return map;
  }

  ConversationsCompanion toCompanion(bool nullToAbsent) {
    return ConversationsCompanion(
      roomId: Value(roomId),
      conversationKey: Value(conversationKey),
      lastReadId: lastReadId == null && nullToAbsent
          ? const Value.absent()
          : Value(lastReadId),
      reachedStart: Value(reachedStart),
    );
  }

  factory ConversationStateRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ConversationStateRow(
      roomId: serializer.fromJson<String>(json['roomId']),
      conversationKey: serializer.fromJson<String>(json['conversationKey']),
      lastReadId: serializer.fromJson<String?>(json['lastReadId']),
      reachedStart: serializer.fromJson<bool>(json['reachedStart']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'roomId': serializer.toJson<String>(roomId),
      'conversationKey': serializer.toJson<String>(conversationKey),
      'lastReadId': serializer.toJson<String?>(lastReadId),
      'reachedStart': serializer.toJson<bool>(reachedStart),
    };
  }

  ConversationStateRow copyWith({
    String? roomId,
    String? conversationKey,
    Value<String?> lastReadId = const Value.absent(),
    bool? reachedStart,
  }) => ConversationStateRow(
    roomId: roomId ?? this.roomId,
    conversationKey: conversationKey ?? this.conversationKey,
    lastReadId: lastReadId.present ? lastReadId.value : this.lastReadId,
    reachedStart: reachedStart ?? this.reachedStart,
  );
  ConversationStateRow copyWithCompanion(ConversationsCompanion data) {
    return ConversationStateRow(
      roomId: data.roomId.present ? data.roomId.value : this.roomId,
      conversationKey: data.conversationKey.present
          ? data.conversationKey.value
          : this.conversationKey,
      lastReadId: data.lastReadId.present
          ? data.lastReadId.value
          : this.lastReadId,
      reachedStart: data.reachedStart.present
          ? data.reachedStart.value
          : this.reachedStart,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ConversationStateRow(')
          ..write('roomId: $roomId, ')
          ..write('conversationKey: $conversationKey, ')
          ..write('lastReadId: $lastReadId, ')
          ..write('reachedStart: $reachedStart')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(roomId, conversationKey, lastReadId, reachedStart);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ConversationStateRow &&
          other.roomId == this.roomId &&
          other.conversationKey == this.conversationKey &&
          other.lastReadId == this.lastReadId &&
          other.reachedStart == this.reachedStart);
}

class ConversationsCompanion extends UpdateCompanion<ConversationStateRow> {
  final Value<String> roomId;
  final Value<String> conversationKey;
  final Value<String?> lastReadId;
  final Value<bool> reachedStart;
  final Value<int> rowid;
  const ConversationsCompanion({
    this.roomId = const Value.absent(),
    this.conversationKey = const Value.absent(),
    this.lastReadId = const Value.absent(),
    this.reachedStart = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ConversationsCompanion.insert({
    required String roomId,
    required String conversationKey,
    this.lastReadId = const Value.absent(),
    this.reachedStart = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : roomId = Value(roomId),
       conversationKey = Value(conversationKey);
  static Insertable<ConversationStateRow> custom({
    Expression<String>? roomId,
    Expression<String>? conversationKey,
    Expression<String>? lastReadId,
    Expression<bool>? reachedStart,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (roomId != null) 'room_id': roomId,
      if (conversationKey != null) 'conversation_key': conversationKey,
      if (lastReadId != null) 'last_read_id': lastReadId,
      if (reachedStart != null) 'reached_start': reachedStart,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ConversationsCompanion copyWith({
    Value<String>? roomId,
    Value<String>? conversationKey,
    Value<String?>? lastReadId,
    Value<bool>? reachedStart,
    Value<int>? rowid,
  }) {
    return ConversationsCompanion(
      roomId: roomId ?? this.roomId,
      conversationKey: conversationKey ?? this.conversationKey,
      lastReadId: lastReadId ?? this.lastReadId,
      reachedStart: reachedStart ?? this.reachedStart,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (roomId.present) {
      map['room_id'] = Variable<String>(roomId.value);
    }
    if (conversationKey.present) {
      map['conversation_key'] = Variable<String>(conversationKey.value);
    }
    if (lastReadId.present) {
      map['last_read_id'] = Variable<String>(lastReadId.value);
    }
    if (reachedStart.present) {
      map['reached_start'] = Variable<bool>(reachedStart.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ConversationsCompanion(')
          ..write('roomId: $roomId, ')
          ..write('conversationKey: $conversationKey, ')
          ..write('lastReadId: $lastReadId, ')
          ..write('reachedStart: $reachedStart, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PhrasesTable extends Phrases with TableInfo<$PhrasesTable, PhrasesRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PhrasesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<String> version = GeneratedColumn<String>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _jsonMeta = const VerificationMeta('json');
  @override
  late final GeneratedColumn<String> json = GeneratedColumn<String>(
    'json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, version, json];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'phrases';
  @override
  VerificationContext validateIntegrity(
    Insertable<PhrasesRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    } else if (isInserting) {
      context.missing(_versionMeta);
    }
    if (data.containsKey('json')) {
      context.handle(
        _jsonMeta,
        json.isAcceptableOrUnknown(data['json']!, _jsonMeta),
      );
    } else if (isInserting) {
      context.missing(_jsonMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PhrasesRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PhrasesRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}version'],
      )!,
      json: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}json'],
      )!,
    );
  }

  @override
  $PhrasesTable createAlias(String alias) {
    return $PhrasesTable(attachedDatabase, alias);
  }
}

class PhrasesRow extends DataClass implements Insertable<PhrasesRow> {
  final int id;
  final String version;
  final String json;
  const PhrasesRow({
    required this.id,
    required this.version,
    required this.json,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['version'] = Variable<String>(version);
    map['json'] = Variable<String>(json);
    return map;
  }

  PhrasesCompanion toCompanion(bool nullToAbsent) {
    return PhrasesCompanion(
      id: Value(id),
      version: Value(version),
      json: Value(json),
    );
  }

  factory PhrasesRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PhrasesRow(
      id: serializer.fromJson<int>(json['id']),
      version: serializer.fromJson<String>(json['version']),
      json: serializer.fromJson<String>(json['json']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'version': serializer.toJson<String>(version),
      'json': serializer.toJson<String>(json),
    };
  }

  PhrasesRow copyWith({int? id, String? version, String? json}) => PhrasesRow(
    id: id ?? this.id,
    version: version ?? this.version,
    json: json ?? this.json,
  );
  PhrasesRow copyWithCompanion(PhrasesCompanion data) {
    return PhrasesRow(
      id: data.id.present ? data.id.value : this.id,
      version: data.version.present ? data.version.value : this.version,
      json: data.json.present ? data.json.value : this.json,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PhrasesRow(')
          ..write('id: $id, ')
          ..write('version: $version, ')
          ..write('json: $json')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, version, json);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PhrasesRow &&
          other.id == this.id &&
          other.version == this.version &&
          other.json == this.json);
}

class PhrasesCompanion extends UpdateCompanion<PhrasesRow> {
  final Value<int> id;
  final Value<String> version;
  final Value<String> json;
  const PhrasesCompanion({
    this.id = const Value.absent(),
    this.version = const Value.absent(),
    this.json = const Value.absent(),
  });
  PhrasesCompanion.insert({
    this.id = const Value.absent(),
    required String version,
    required String json,
  }) : version = Value(version),
       json = Value(json);
  static Insertable<PhrasesRow> custom({
    Expression<int>? id,
    Expression<String>? version,
    Expression<String>? json,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (version != null) 'version': version,
      if (json != null) 'json': json,
    });
  }

  PhrasesCompanion copyWith({
    Value<int>? id,
    Value<String>? version,
    Value<String>? json,
  }) {
    return PhrasesCompanion(
      id: id ?? this.id,
      version: version ?? this.version,
      json: json ?? this.json,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (version.present) {
      map['version'] = Variable<String>(version.value);
    }
    if (json.present) {
      map['json'] = Variable<String>(json.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PhrasesCompanion(')
          ..write('id: $id, ')
          ..write('version: $version, ')
          ..write('json: $json')
          ..write(')'))
        .toString();
  }
}

abstract class _$ChatDatabase extends GeneratedDatabase {
  _$ChatDatabase(QueryExecutor e) : super(e);
  $ChatDatabaseManager get managers => $ChatDatabaseManager(this);
  late final $MessagesTable messages = $MessagesTable(this);
  late final $OutboxTable outbox = $OutboxTable(this);
  late final $RoomSyncsTable roomSyncs = $RoomSyncsTable(this);
  late final $ConversationsTable conversations = $ConversationsTable(this);
  late final $PhrasesTable phrases = $PhrasesTable(this);
  late final Index messagesConversation = Index(
    'messages_conversation',
    'CREATE INDEX messages_conversation ON messages (room_id, conversation_key, id)',
  );
  late final Index messagesRoom = Index(
    'messages_room',
    'CREATE INDEX messages_room ON messages (room_id, id)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    messages,
    outbox,
    roomSyncs,
    conversations,
    phrases,
    messagesConversation,
    messagesRoom,
  ];
}

typedef $$MessagesTableCreateCompanionBuilder = MessagesCompanion Function({
  required String id,
  required String roomId,
  required String conversationKey,
  required String senderId,
  Value<String?> senderNickname,
  Value<String?> senderPet,
  required bool mine,
  required MessageKind kind,
  Value<String?> phraseId,
  required String srcLang,
  required String body,
  Value<String?> clientMsgId,
  required bool polishRequested,
  required int createdAt,
  Value<String?> deliveryId,
  Value<String?> targetLang,
  Value<String?> baseText,
  Value<TranslationStatus?> translation,
  Value<String?> polishedText,
  Value<PolishStatus?> polish,
  Value<int> rowid,
});
typedef $$MessagesTableUpdateCompanionBuilder = MessagesCompanion Function({
  Value<String> id,
  Value<String> roomId,
  Value<String> conversationKey,
  Value<String> senderId,
  Value<String?> senderNickname,
  Value<String?> senderPet,
  Value<bool> mine,
  Value<MessageKind> kind,
  Value<String?> phraseId,
  Value<String> srcLang,
  Value<String> body,
  Value<String?> clientMsgId,
  Value<bool> polishRequested,
  Value<int> createdAt,
  Value<String?> deliveryId,
  Value<String?> targetLang,
  Value<String?> baseText,
  Value<TranslationStatus?> translation,
  Value<String?> polishedText,
  Value<PolishStatus?> polish,
  Value<int> rowid,
});

class $$MessagesTableFilterComposer
    extends Composer<_$ChatDatabase, $MessagesTable> {
  $$MessagesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get roomId => $composableBuilder(
    column: $table.roomId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get conversationKey => $composableBuilder(
    column: $table.conversationKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get senderId => $composableBuilder(
    column: $table.senderId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get senderNickname => $composableBuilder(
    column: $table.senderNickname,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get senderPet => $composableBuilder(
    column: $table.senderPet,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get mine => $composableBuilder(
    column: $table.mine,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<MessageKind, MessageKind, String> get kind =>
      $composableBuilder(
        column: $table.kind,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get phraseId => $composableBuilder(
    column: $table.phraseId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get srcLang => $composableBuilder(
    column: $table.srcLang,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get clientMsgId => $composableBuilder(
    column: $table.clientMsgId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get polishRequested => $composableBuilder(
    column: $table.polishRequested,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deliveryId => $composableBuilder(
    column: $table.deliveryId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get targetLang => $composableBuilder(
    column: $table.targetLang,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get baseText => $composableBuilder(
    column: $table.baseText,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<TranslationStatus?, TranslationStatus, String>
  get translation => $composableBuilder(
    column: $table.translation,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get polishedText => $composableBuilder(
    column: $table.polishedText,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<PolishStatus?, PolishStatus, String>
  get polish => $composableBuilder(
    column: $table.polish,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );
}

class $$MessagesTableOrderingComposer
    extends Composer<_$ChatDatabase, $MessagesTable> {
  $$MessagesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get roomId => $composableBuilder(
    column: $table.roomId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get conversationKey => $composableBuilder(
    column: $table.conversationKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get senderId => $composableBuilder(
    column: $table.senderId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get senderNickname => $composableBuilder(
    column: $table.senderNickname,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get senderPet => $composableBuilder(
    column: $table.senderPet,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get mine => $composableBuilder(
    column: $table.mine,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get phraseId => $composableBuilder(
    column: $table.phraseId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get srcLang => $composableBuilder(
    column: $table.srcLang,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get clientMsgId => $composableBuilder(
    column: $table.clientMsgId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get polishRequested => $composableBuilder(
    column: $table.polishRequested,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deliveryId => $composableBuilder(
    column: $table.deliveryId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get targetLang => $composableBuilder(
    column: $table.targetLang,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get baseText => $composableBuilder(
    column: $table.baseText,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get translation => $composableBuilder(
    column: $table.translation,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get polishedText => $composableBuilder(
    column: $table.polishedText,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get polish => $composableBuilder(
    column: $table.polish,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MessagesTableAnnotationComposer
    extends Composer<_$ChatDatabase, $MessagesTable> {
  $$MessagesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get roomId =>
      $composableBuilder(column: $table.roomId, builder: (column) => column);

  GeneratedColumn<String> get conversationKey => $composableBuilder(
    column: $table.conversationKey,
    builder: (column) => column,
  );

  GeneratedColumn<String> get senderId =>
      $composableBuilder(column: $table.senderId, builder: (column) => column);

  GeneratedColumn<String> get senderNickname => $composableBuilder(
    column: $table.senderNickname,
    builder: (column) => column,
  );

  GeneratedColumn<String> get senderPet =>
      $composableBuilder(column: $table.senderPet, builder: (column) => column);

  GeneratedColumn<bool> get mine =>
      $composableBuilder(column: $table.mine, builder: (column) => column);

  GeneratedColumnWithTypeConverter<MessageKind, String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get phraseId =>
      $composableBuilder(column: $table.phraseId, builder: (column) => column);

  GeneratedColumn<String> get srcLang =>
      $composableBuilder(column: $table.srcLang, builder: (column) => column);

  GeneratedColumn<String> get body =>
      $composableBuilder(column: $table.body, builder: (column) => column);

  GeneratedColumn<String> get clientMsgId => $composableBuilder(
    column: $table.clientMsgId,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get polishRequested => $composableBuilder(
    column: $table.polishRequested,
    builder: (column) => column,
  );

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get deliveryId => $composableBuilder(
    column: $table.deliveryId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get targetLang => $composableBuilder(
    column: $table.targetLang,
    builder: (column) => column,
  );

  GeneratedColumn<String> get baseText =>
      $composableBuilder(column: $table.baseText, builder: (column) => column);

  GeneratedColumnWithTypeConverter<TranslationStatus?, String>
  get translation => $composableBuilder(
    column: $table.translation,
    builder: (column) => column,
  );

  GeneratedColumn<String> get polishedText => $composableBuilder(
    column: $table.polishedText,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<PolishStatus?, String> get polish =>
      $composableBuilder(column: $table.polish, builder: (column) => column);
}

class $$MessagesTableTableManager
    extends
        RootTableManager<
          _$ChatDatabase,
          $MessagesTable,
          MessageRow,
          $$MessagesTableFilterComposer,
          $$MessagesTableOrderingComposer,
          $$MessagesTableAnnotationComposer,
          $$MessagesTableCreateCompanionBuilder,
          $$MessagesTableUpdateCompanionBuilder,
          (
            MessageRow,
            BaseReferences<_$ChatDatabase, $MessagesTable, MessageRow>,
          ),
          MessageRow,
          PrefetchHooks Function()
        > {
  $$MessagesTableTableManager(_$ChatDatabase db, $MessagesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MessagesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MessagesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MessagesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> roomId = const Value.absent(),
                Value<String> conversationKey = const Value.absent(),
                Value<String> senderId = const Value.absent(),
                Value<String?> senderNickname = const Value.absent(),
                Value<String?> senderPet = const Value.absent(),
                Value<bool> mine = const Value.absent(),
                Value<MessageKind> kind = const Value.absent(),
                Value<String?> phraseId = const Value.absent(),
                Value<String> srcLang = const Value.absent(),
                Value<String> body = const Value.absent(),
                Value<String?> clientMsgId = const Value.absent(),
                Value<bool> polishRequested = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<String?> deliveryId = const Value.absent(),
                Value<String?> targetLang = const Value.absent(),
                Value<String?> baseText = const Value.absent(),
                Value<TranslationStatus?> translation = const Value.absent(),
                Value<String?> polishedText = const Value.absent(),
                Value<PolishStatus?> polish = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MessagesCompanion(
                id: id,
                roomId: roomId,
                conversationKey: conversationKey,
                senderId: senderId,
                senderNickname: senderNickname,
                senderPet: senderPet,
                mine: mine,
                kind: kind,
                phraseId: phraseId,
                srcLang: srcLang,
                body: body,
                clientMsgId: clientMsgId,
                polishRequested: polishRequested,
                createdAt: createdAt,
                deliveryId: deliveryId,
                targetLang: targetLang,
                baseText: baseText,
                translation: translation,
                polishedText: polishedText,
                polish: polish,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String roomId,
                required String conversationKey,
                required String senderId,
                Value<String?> senderNickname = const Value.absent(),
                Value<String?> senderPet = const Value.absent(),
                required bool mine,
                required MessageKind kind,
                Value<String?> phraseId = const Value.absent(),
                required String srcLang,
                required String body,
                Value<String?> clientMsgId = const Value.absent(),
                required bool polishRequested,
                required int createdAt,
                Value<String?> deliveryId = const Value.absent(),
                Value<String?> targetLang = const Value.absent(),
                Value<String?> baseText = const Value.absent(),
                Value<TranslationStatus?> translation = const Value.absent(),
                Value<String?> polishedText = const Value.absent(),
                Value<PolishStatus?> polish = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MessagesCompanion.insert(
                id: id,
                roomId: roomId,
                conversationKey: conversationKey,
                senderId: senderId,
                senderNickname: senderNickname,
                senderPet: senderPet,
                mine: mine,
                kind: kind,
                phraseId: phraseId,
                srcLang: srcLang,
                body: body,
                clientMsgId: clientMsgId,
                polishRequested: polishRequested,
                createdAt: createdAt,
                deliveryId: deliveryId,
                targetLang: targetLang,
                baseText: baseText,
                translation: translation,
                polishedText: polishedText,
                polish: polish,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MessagesTable, MessageRow>(table),
                  BaseReferences<_$ChatDatabase, $MessagesTable, MessageRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$MessagesTableProcessedTableManager =
    ProcessedTableManager<
      _$ChatDatabase,
      $MessagesTable,
      MessageRow,
      $$MessagesTableFilterComposer,
      $$MessagesTableOrderingComposer,
      $$MessagesTableAnnotationComposer,
      $$MessagesTableCreateCompanionBuilder,
      $$MessagesTableUpdateCompanionBuilder,
      (MessageRow, BaseReferences<_$ChatDatabase, $MessagesTable, MessageRow>),
      MessageRow,
      PrefetchHooks Function()
    >;
typedef $$OutboxTableCreateCompanionBuilder = OutboxCompanion Function({
  required String clientMsgId,
  required String roomId,
  required String conversationKey,
  required MessageKind kind,
  Value<String?> body,
  Value<String?> phraseId,
  required bool polish,
  required int createdAt,
  required OutboxState state,
  required int attempts,
  Value<String?> errorCode,
  Value<String?> errorReason,
  Value<int> rowid,
});
typedef $$OutboxTableUpdateCompanionBuilder = OutboxCompanion Function({
  Value<String> clientMsgId,
  Value<String> roomId,
  Value<String> conversationKey,
  Value<MessageKind> kind,
  Value<String?> body,
  Value<String?> phraseId,
  Value<bool> polish,
  Value<int> createdAt,
  Value<OutboxState> state,
  Value<int> attempts,
  Value<String?> errorCode,
  Value<String?> errorReason,
  Value<int> rowid,
});

class $$OutboxTableFilterComposer
    extends Composer<_$ChatDatabase, $OutboxTable> {
  $$OutboxTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get clientMsgId => $composableBuilder(
    column: $table.clientMsgId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get roomId => $composableBuilder(
    column: $table.roomId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get conversationKey => $composableBuilder(
    column: $table.conversationKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<MessageKind, MessageKind, String> get kind =>
      $composableBuilder(
        column: $table.kind,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get phraseId => $composableBuilder(
    column: $table.phraseId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get polish => $composableBuilder(
    column: $table.polish,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<OutboxState, OutboxState, String> get state =>
      $composableBuilder(
        column: $table.state,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get attempts => $composableBuilder(
    column: $table.attempts,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get errorCode => $composableBuilder(
    column: $table.errorCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get errorReason => $composableBuilder(
    column: $table.errorReason,
    builder: (column) => ColumnFilters(column),
  );
}

class $$OutboxTableOrderingComposer
    extends Composer<_$ChatDatabase, $OutboxTable> {
  $$OutboxTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get clientMsgId => $composableBuilder(
    column: $table.clientMsgId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get roomId => $composableBuilder(
    column: $table.roomId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get conversationKey => $composableBuilder(
    column: $table.conversationKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get phraseId => $composableBuilder(
    column: $table.phraseId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get polish => $composableBuilder(
    column: $table.polish,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get state => $composableBuilder(
    column: $table.state,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get attempts => $composableBuilder(
    column: $table.attempts,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get errorCode => $composableBuilder(
    column: $table.errorCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get errorReason => $composableBuilder(
    column: $table.errorReason,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$OutboxTableAnnotationComposer
    extends Composer<_$ChatDatabase, $OutboxTable> {
  $$OutboxTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get clientMsgId => $composableBuilder(
    column: $table.clientMsgId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get roomId =>
      $composableBuilder(column: $table.roomId, builder: (column) => column);

  GeneratedColumn<String> get conversationKey => $composableBuilder(
    column: $table.conversationKey,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<MessageKind, String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get body =>
      $composableBuilder(column: $table.body, builder: (column) => column);

  GeneratedColumn<String> get phraseId =>
      $composableBuilder(column: $table.phraseId, builder: (column) => column);

  GeneratedColumn<bool> get polish =>
      $composableBuilder(column: $table.polish, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumnWithTypeConverter<OutboxState, String> get state =>
      $composableBuilder(column: $table.state, builder: (column) => column);

  GeneratedColumn<int> get attempts =>
      $composableBuilder(column: $table.attempts, builder: (column) => column);

  GeneratedColumn<String> get errorCode =>
      $composableBuilder(column: $table.errorCode, builder: (column) => column);

  GeneratedColumn<String> get errorReason => $composableBuilder(
    column: $table.errorReason,
    builder: (column) => column,
  );
}

class $$OutboxTableTableManager
    extends
        RootTableManager<
          _$ChatDatabase,
          $OutboxTable,
          OutboxRow,
          $$OutboxTableFilterComposer,
          $$OutboxTableOrderingComposer,
          $$OutboxTableAnnotationComposer,
          $$OutboxTableCreateCompanionBuilder,
          $$OutboxTableUpdateCompanionBuilder,
          (OutboxRow, BaseReferences<_$ChatDatabase, $OutboxTable, OutboxRow>),
          OutboxRow,
          PrefetchHooks Function()
        > {
  $$OutboxTableTableManager(_$ChatDatabase db, $OutboxTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$OutboxTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$OutboxTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$OutboxTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> clientMsgId = const Value.absent(),
                Value<String> roomId = const Value.absent(),
                Value<String> conversationKey = const Value.absent(),
                Value<MessageKind> kind = const Value.absent(),
                Value<String?> body = const Value.absent(),
                Value<String?> phraseId = const Value.absent(),
                Value<bool> polish = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<OutboxState> state = const Value.absent(),
                Value<int> attempts = const Value.absent(),
                Value<String?> errorCode = const Value.absent(),
                Value<String?> errorReason = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => OutboxCompanion(
                clientMsgId: clientMsgId,
                roomId: roomId,
                conversationKey: conversationKey,
                kind: kind,
                body: body,
                phraseId: phraseId,
                polish: polish,
                createdAt: createdAt,
                state: state,
                attempts: attempts,
                errorCode: errorCode,
                errorReason: errorReason,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String clientMsgId,
                required String roomId,
                required String conversationKey,
                required MessageKind kind,
                Value<String?> body = const Value.absent(),
                Value<String?> phraseId = const Value.absent(),
                required bool polish,
                required int createdAt,
                required OutboxState state,
                required int attempts,
                Value<String?> errorCode = const Value.absent(),
                Value<String?> errorReason = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => OutboxCompanion.insert(
                clientMsgId: clientMsgId,
                roomId: roomId,
                conversationKey: conversationKey,
                kind: kind,
                body: body,
                phraseId: phraseId,
                polish: polish,
                createdAt: createdAt,
                state: state,
                attempts: attempts,
                errorCode: errorCode,
                errorReason: errorReason,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$OutboxTable, OutboxRow>(table),
                  BaseReferences<_$ChatDatabase, $OutboxTable, OutboxRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$OutboxTableProcessedTableManager =
    ProcessedTableManager<
      _$ChatDatabase,
      $OutboxTable,
      OutboxRow,
      $$OutboxTableFilterComposer,
      $$OutboxTableOrderingComposer,
      $$OutboxTableAnnotationComposer,
      $$OutboxTableCreateCompanionBuilder,
      $$OutboxTableUpdateCompanionBuilder,
      (OutboxRow, BaseReferences<_$ChatDatabase, $OutboxTable, OutboxRow>),
      OutboxRow,
      PrefetchHooks Function()
    >;
typedef $$RoomSyncsTableCreateCompanionBuilder = RoomSyncsCompanion Function({
  required String roomId,
  required bool synced,
  Value<String?> cursor,
  Value<String?> baseline,
  Value<int> rowid,
});
typedef $$RoomSyncsTableUpdateCompanionBuilder = RoomSyncsCompanion Function({
  Value<String> roomId,
  Value<bool> synced,
  Value<String?> cursor,
  Value<String?> baseline,
  Value<int> rowid,
});

class $$RoomSyncsTableFilterComposer
    extends Composer<_$ChatDatabase, $RoomSyncsTable> {
  $$RoomSyncsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get roomId => $composableBuilder(
    column: $table.roomId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get synced => $composableBuilder(
    column: $table.synced,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get cursor => $composableBuilder(
    column: $table.cursor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get baseline => $composableBuilder(
    column: $table.baseline,
    builder: (column) => ColumnFilters(column),
  );
}

class $$RoomSyncsTableOrderingComposer
    extends Composer<_$ChatDatabase, $RoomSyncsTable> {
  $$RoomSyncsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get roomId => $composableBuilder(
    column: $table.roomId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get synced => $composableBuilder(
    column: $table.synced,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get cursor => $composableBuilder(
    column: $table.cursor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get baseline => $composableBuilder(
    column: $table.baseline,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RoomSyncsTableAnnotationComposer
    extends Composer<_$ChatDatabase, $RoomSyncsTable> {
  $$RoomSyncsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get roomId =>
      $composableBuilder(column: $table.roomId, builder: (column) => column);

  GeneratedColumn<bool> get synced =>
      $composableBuilder(column: $table.synced, builder: (column) => column);

  GeneratedColumn<String> get cursor =>
      $composableBuilder(column: $table.cursor, builder: (column) => column);

  GeneratedColumn<String> get baseline =>
      $composableBuilder(column: $table.baseline, builder: (column) => column);
}

class $$RoomSyncsTableTableManager
    extends
        RootTableManager<
          _$ChatDatabase,
          $RoomSyncsTable,
          RoomSyncRow,
          $$RoomSyncsTableFilterComposer,
          $$RoomSyncsTableOrderingComposer,
          $$RoomSyncsTableAnnotationComposer,
          $$RoomSyncsTableCreateCompanionBuilder,
          $$RoomSyncsTableUpdateCompanionBuilder,
          (
            RoomSyncRow,
            BaseReferences<_$ChatDatabase, $RoomSyncsTable, RoomSyncRow>,
          ),
          RoomSyncRow,
          PrefetchHooks Function()
        > {
  $$RoomSyncsTableTableManager(_$ChatDatabase db, $RoomSyncsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RoomSyncsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RoomSyncsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RoomSyncsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> roomId = const Value.absent(),
                Value<bool> synced = const Value.absent(),
                Value<String?> cursor = const Value.absent(),
                Value<String?> baseline = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RoomSyncsCompanion(
                roomId: roomId,
                synced: synced,
                cursor: cursor,
                baseline: baseline,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String roomId,
                required bool synced,
                Value<String?> cursor = const Value.absent(),
                Value<String?> baseline = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RoomSyncsCompanion.insert(
                roomId: roomId,
                synced: synced,
                cursor: cursor,
                baseline: baseline,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RoomSyncsTable, RoomSyncRow>(table),
                  BaseReferences<_$ChatDatabase, $RoomSyncsTable, RoomSyncRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$RoomSyncsTableProcessedTableManager =
    ProcessedTableManager<
      _$ChatDatabase,
      $RoomSyncsTable,
      RoomSyncRow,
      $$RoomSyncsTableFilterComposer,
      $$RoomSyncsTableOrderingComposer,
      $$RoomSyncsTableAnnotationComposer,
      $$RoomSyncsTableCreateCompanionBuilder,
      $$RoomSyncsTableUpdateCompanionBuilder,
      (
        RoomSyncRow,
        BaseReferences<_$ChatDatabase, $RoomSyncsTable, RoomSyncRow>,
      ),
      RoomSyncRow,
      PrefetchHooks Function()
    >;
typedef $$ConversationsTableCreateCompanionBuilder =
    ConversationsCompanion Function({
      required String roomId,
      required String conversationKey,
      Value<String?> lastReadId,
      Value<bool> reachedStart,
      Value<int> rowid,
    });
typedef $$ConversationsTableUpdateCompanionBuilder =
    ConversationsCompanion Function({
      Value<String> roomId,
      Value<String> conversationKey,
      Value<String?> lastReadId,
      Value<bool> reachedStart,
      Value<int> rowid,
    });

class $$ConversationsTableFilterComposer
    extends Composer<_$ChatDatabase, $ConversationsTable> {
  $$ConversationsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get roomId => $composableBuilder(
    column: $table.roomId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get conversationKey => $composableBuilder(
    column: $table.conversationKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastReadId => $composableBuilder(
    column: $table.lastReadId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get reachedStart => $composableBuilder(
    column: $table.reachedStart,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ConversationsTableOrderingComposer
    extends Composer<_$ChatDatabase, $ConversationsTable> {
  $$ConversationsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get roomId => $composableBuilder(
    column: $table.roomId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get conversationKey => $composableBuilder(
    column: $table.conversationKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastReadId => $composableBuilder(
    column: $table.lastReadId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get reachedStart => $composableBuilder(
    column: $table.reachedStart,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ConversationsTableAnnotationComposer
    extends Composer<_$ChatDatabase, $ConversationsTable> {
  $$ConversationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get roomId =>
      $composableBuilder(column: $table.roomId, builder: (column) => column);

  GeneratedColumn<String> get conversationKey => $composableBuilder(
    column: $table.conversationKey,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lastReadId => $composableBuilder(
    column: $table.lastReadId,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get reachedStart => $composableBuilder(
    column: $table.reachedStart,
    builder: (column) => column,
  );
}

class $$ConversationsTableTableManager
    extends
        RootTableManager<
          _$ChatDatabase,
          $ConversationsTable,
          ConversationStateRow,
          $$ConversationsTableFilterComposer,
          $$ConversationsTableOrderingComposer,
          $$ConversationsTableAnnotationComposer,
          $$ConversationsTableCreateCompanionBuilder,
          $$ConversationsTableUpdateCompanionBuilder,
          (
            ConversationStateRow,
            BaseReferences<
              _$ChatDatabase,
              $ConversationsTable,
              ConversationStateRow
            >,
          ),
          ConversationStateRow,
          PrefetchHooks Function()
        > {
  $$ConversationsTableTableManager(_$ChatDatabase db, $ConversationsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ConversationsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ConversationsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ConversationsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> roomId = const Value.absent(),
                Value<String> conversationKey = const Value.absent(),
                Value<String?> lastReadId = const Value.absent(),
                Value<bool> reachedStart = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ConversationsCompanion(
                roomId: roomId,
                conversationKey: conversationKey,
                lastReadId: lastReadId,
                reachedStart: reachedStart,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String roomId,
                required String conversationKey,
                Value<String?> lastReadId = const Value.absent(),
                Value<bool> reachedStart = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ConversationsCompanion.insert(
                roomId: roomId,
                conversationKey: conversationKey,
                lastReadId: lastReadId,
                reachedStart: reachedStart,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ConversationsTable, ConversationStateRow>(table),
                  BaseReferences<
                    _$ChatDatabase,
                    $ConversationsTable,
                    ConversationStateRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ConversationsTableProcessedTableManager =
    ProcessedTableManager<
      _$ChatDatabase,
      $ConversationsTable,
      ConversationStateRow,
      $$ConversationsTableFilterComposer,
      $$ConversationsTableOrderingComposer,
      $$ConversationsTableAnnotationComposer,
      $$ConversationsTableCreateCompanionBuilder,
      $$ConversationsTableUpdateCompanionBuilder,
      (
        ConversationStateRow,
        BaseReferences<
          _$ChatDatabase,
          $ConversationsTable,
          ConversationStateRow
        >,
      ),
      ConversationStateRow,
      PrefetchHooks Function()
    >;
typedef $$PhrasesTableCreateCompanionBuilder = PhrasesCompanion Function({
  Value<int> id,
  required String version,
  required String json,
});
typedef $$PhrasesTableUpdateCompanionBuilder = PhrasesCompanion Function({
  Value<int> id,
  Value<String> version,
  Value<String> json,
});

class $$PhrasesTableFilterComposer
    extends Composer<_$ChatDatabase, $PhrasesTable> {
  $$PhrasesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get json => $composableBuilder(
    column: $table.json,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PhrasesTableOrderingComposer
    extends Composer<_$ChatDatabase, $PhrasesTable> {
  $$PhrasesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get json => $composableBuilder(
    column: $table.json,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PhrasesTableAnnotationComposer
    extends Composer<_$ChatDatabase, $PhrasesTable> {
  $$PhrasesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<String> get json =>
      $composableBuilder(column: $table.json, builder: (column) => column);
}

class $$PhrasesTableTableManager
    extends
        RootTableManager<
          _$ChatDatabase,
          $PhrasesTable,
          PhrasesRow,
          $$PhrasesTableFilterComposer,
          $$PhrasesTableOrderingComposer,
          $$PhrasesTableAnnotationComposer,
          $$PhrasesTableCreateCompanionBuilder,
          $$PhrasesTableUpdateCompanionBuilder,
          (
            PhrasesRow,
            BaseReferences<_$ChatDatabase, $PhrasesTable, PhrasesRow>,
          ),
          PhrasesRow,
          PrefetchHooks Function()
        > {
  $$PhrasesTableTableManager(_$ChatDatabase db, $PhrasesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PhrasesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PhrasesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PhrasesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> version = const Value.absent(),
            Value<String> json = const Value.absent(),
          }) => PhrasesCompanion(id: id, version: version, json: json),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String version,
            required String json,
          }) => PhrasesCompanion.insert(id: id, version: version, json: json),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PhrasesTable, PhrasesRow>(table),
                  BaseReferences<_$ChatDatabase, $PhrasesTable, PhrasesRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PhrasesTableProcessedTableManager =
    ProcessedTableManager<
      _$ChatDatabase,
      $PhrasesTable,
      PhrasesRow,
      $$PhrasesTableFilterComposer,
      $$PhrasesTableOrderingComposer,
      $$PhrasesTableAnnotationComposer,
      $$PhrasesTableCreateCompanionBuilder,
      $$PhrasesTableUpdateCompanionBuilder,
      (PhrasesRow, BaseReferences<_$ChatDatabase, $PhrasesTable, PhrasesRow>),
      PhrasesRow,
      PrefetchHooks Function()
    >;

class $ChatDatabaseManager {
  final _$ChatDatabase _db;
  $ChatDatabaseManager(this._db);
  $$MessagesTableTableManager get messages =>
      $$MessagesTableTableManager(_db, _db.messages);
  $$OutboxTableTableManager get outbox =>
      $$OutboxTableTableManager(_db, _db.outbox);
  $$RoomSyncsTableTableManager get roomSyncs =>
      $$RoomSyncsTableTableManager(_db, _db.roomSyncs);
  $$ConversationsTableTableManager get conversations =>
      $$ConversationsTableTableManager(_db, _db.conversations);
  $$PhrasesTableTableManager get phrases =>
      $$PhrasesTableTableManager(_db, _db.phrases);
}
